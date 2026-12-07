//! The documents the client has open, as the supervisor follows them: a
//! worker that replaces another gets them opened again.

use crate::lsp::capabilities::{ClientCapabilities, PositionEncoding};
use crate::lsp::utils::apply_document_changes;
use lsp_server::Notification;
use lsp_types::notification::{
    DidChangeTextDocument, DidCloseTextDocument, DidOpenTextDocument, Notification as _,
};
use lsp_types::{
    DidChangeTextDocumentParams, DidCloseTextDocumentParams, DidOpenTextDocumentParams,
    TextDocumentItem,
};
use std::collections::{BTreeMap, BTreeSet};

pub(crate) struct Documents {
    encoding: PositionEncoding,
    open: BTreeMap<String, TextDocumentItem>,
    /// The open documents that are larger than the limit: the worker has
    /// them with an empty text
    blank: BTreeSet<String>,
    limit: usize,
}

impl Default for Documents {
    fn default() -> Self {
        Documents {
            encoding: ClientCapabilities::new(Default::default()).negotiated_encoding(),
            open: BTreeMap::new(),
            blank: BTreeSet::new(),
            limit: fpp_fs::MAX_FILE_BYTES as usize,
        }
    }
}

impl Documents {
    /// Reads the position encoding from the parameters of `initialize`: the
    /// one the worker negotiates from the same parameters.
    pub(crate) fn set_encoding(&mut self, initialize: &serde_json::Value) {
        let capabilities = initialize
            .get("capabilities")
            .and_then(|value| serde_json::from_value(value.clone()).ok())
            .unwrap_or_default();
        self.encoding = ClientCapabilities::new(capabilities).negotiated_encoding();
    }

    /// Follows a notification of the client. Returns whether it changes the
    /// set or the text of the open documents.
    pub(crate) fn track(&mut self, notification: &Notification) -> bool {
        let params = notification.params.clone();
        match notification.method.as_str() {
            DidOpenTextDocument::METHOD => {
                if let Ok(open) = serde_json::from_value::<DidOpenTextDocumentParams>(params) {
                    let uri = open.text_document.uri.as_str().to_string();
                    self.open.insert(uri, open.text_document);
                }
            }
            DidChangeTextDocument::METHOD => {
                if let Ok(change) = serde_json::from_value::<DidChangeTextDocumentParams>(params)
                    && let Some(document) = self.open.get_mut(change.text_document.uri.as_str())
                {
                    document.version = change.text_document.version;
                    document.text = apply_document_changes(
                        self.encoding,
                        std::mem::take(&mut document.text),
                        change.content_changes,
                    );
                }
            }
            DidCloseTextDocument::METHOD => {
                if let Ok(close) = serde_json::from_value::<DidCloseTextDocumentParams>(params) {
                    self.open.remove(close.text_document.uri.as_str());
                    self.blank.remove(close.text_document.uri.as_str());
                }
            }
            _ => return false,
        }
        true
    }

    /// What the worker is told instead of a notification that was just
    /// [tracked](Self::track): a document larger than the limit is empty for
    /// the worker. With it, the document whose state the client must be told,
    /// and whether it is too large.
    pub(crate) fn for_worker(
        &mut self,
        notification: Notification,
    ) -> (Notification, Option<(String, bool)>) {
        let method = notification.method.as_str();
        let is_open = method == DidOpenTextDocument::METHOD;
        if !is_open && method != DidChangeTextDocument::METHOD {
            return (notification, None);
        }
        let uri = notification.params.pointer("/textDocument/uri");
        let Some(uri) = uri.and_then(|uri| uri.as_str()).map(str::to_string) else {
            return (notification, None);
        };
        let Some(document) = self.open.get(&uri) else {
            let was_blank = self.blank.remove(&uri);
            return (notification, was_blank.then_some((uri, false)));
        };
        let large = document.text.len() > self.limit;
        let was_blank = self.blank.contains(&uri);
        if !large && !was_blank {
            return (notification, None);
        }
        let text = if large { "" } else { document.text.as_str() };
        let params = if is_open {
            serde_json::json!({ "textDocument": TextDocumentItem {
                text: text.to_string(),
                ..document.clone()
            }})
        } else {
            serde_json::json!({
                "textDocument": { "uri": uri, "version": document.version },
                "contentChanges": [{ "text": text }],
            })
        };
        if large {
            self.blank.insert(uri.clone());
        } else {
            self.blank.remove(&uri);
        }
        let notification = Notification::new(notification.method, params);
        (
            notification,
            (large != was_blank || is_open).then_some((uri, large)),
        )
    }

    /// The worker has this document with an empty text
    pub(crate) fn is_blank(&self, uri: &str) -> bool {
        self.blank.contains(uri)
    }

    pub(crate) fn limit(&self) -> usize {
        self.limit
    }

    /// The parameters of `textDocument/didOpen` for each open document, as
    /// the worker is to see it
    pub(crate) fn open_notifications(&self) -> Vec<DidOpenTextDocumentParams> {
        let for_worker = |document: &TextDocumentItem| match self.is_blank(document.uri.as_str()) {
            true => TextDocumentItem {
                text: String::new(),
                ..document.clone()
            },
            false => document.clone(),
        };
        self.open
            .values()
            .map(|document| DidOpenTextDocumentParams {
                text_document: for_worker(document),
            })
            .collect()
    }
}

#[cfg(test)]
mod tests {
    use super::Documents;
    use lsp_server::Notification;
    use serde_json::json;

    fn texts(documents: &Documents) -> Vec<(String, i32, String)> {
        documents
            .open_notifications()
            .into_iter()
            .map(|open| open.text_document)
            .map(|document| (document.uri.to_string(), document.version, document.text))
            .collect()
    }

    #[test]
    fn open_documents_are_followed_through_edits() {
        let mut documents = Documents::default();
        let tell = |documents: &mut Documents, method: &str, params| {
            documents.track(&Notification::new(method.to_string(), params))
        };
        let document = |version| json!({ "uri": "file:///a.fpp", "version": version });
        assert!(tell(
            &mut documents,
            "textDocument/didOpen",
            json!({ "textDocument": {
                "uri": "file:///a.fpp", "languageId": "fpp", "version": 1, "text": "constant a = 1\n"
            }}),
        ));
        let range = json!({
            "start": { "line": 0, "character": 13 }, "end": { "line": 0, "character": 14 }
        });
        assert!(tell(
            &mut documents,
            "textDocument/didChange",
            json!({ "textDocument": document(2), "contentChanges": [{ "range": range, "text": "22" }] }),
        ));
        assert_eq!(
            texts(&documents),
            [(
                "file:///a.fpp".to_string(),
                2,
                "constant a = 22\n".to_string()
            )]
        );
        // Not a document event, and one that cannot be read
        assert!(!tell(
            &mut documents,
            "workspace/didChangeWatchedFiles",
            json!({})
        ));
        assert!(tell(&mut documents, "textDocument/didChange", json!([])));
        assert_eq!(texts(&documents).len(), 1);
        assert!(tell(
            &mut documents,
            "textDocument/didClose",
            json!({ "textDocument": { "uri": "file:///a.fpp" } }),
        ));
        assert!(texts(&documents).is_empty());
    }

    #[test]
    fn a_document_over_the_limit_is_empty_for_the_worker() {
        let mut documents = Documents {
            limit: 8,
            ..Documents::default()
        };
        let mut tell = |method: &str, params: serde_json::Value| {
            let notification = Notification::new(method.to_string(), params);
            documents.track(&notification);
            let (sent, state) = documents.for_worker(notification);
            let blank = documents.open_notifications();
            let blank = blank.iter().all(|open| open.text_document.text.is_empty());
            (sent.params, state, blank)
        };
        let uri = "file:///a.fpp";
        let document = |version| json!({ "uri": uri, "version": version });
        let insert = |text: &str| {
            let at = json!({ "line": 0, "character": 0 });
            json!([{ "range": { "start": at, "end": at }, "text": text }])
        };

        let open = json!({ "textDocument": {
            "uri": uri, "languageId": "fpp", "version": 1, "text": "12345678"
        }});
        let (sent, state, blank) = tell("textDocument/didOpen", open.clone());
        assert_eq!((sent, state, blank), (open, None, false));

        // One byte more: the worker gets an empty text, the client is told
        let grow = json!({ "textDocument": document(2), "contentChanges": insert("0") });
        let (sent, state, blank) = tell("textDocument/didChange", grow);
        let emptied = json!({ "textDocument": document(2), "contentChanges": [{ "text": "" }] });
        assert_eq!(
            (sent, state, blank),
            (emptied, Some((uri.to_string(), true)), true)
        );

        // Still too large: nothing new for the client
        let grow = json!({ "textDocument": document(3), "contentChanges": insert("0") });
        let (_, state, blank) = tell("textDocument/didChange", grow);
        assert_eq!((state, blank), (None, true));

        // Small again: the worker gets the whole text
        let shrink = json!({ "textDocument": document(4), "contentChanges": [{ "text": "abc" }] });
        let (sent, state, blank) = tell("textDocument/didChange", shrink.clone());
        assert_eq!(
            (sent, state, blank),
            (shrink, Some((uri.to_string(), false)), false)
        );

        // Opened too large
        let close = json!({ "textDocument": { "uri": uri } });
        tell("textDocument/didClose", close);
        let open = json!({ "textDocument": {
            "uri": uri, "languageId": "fpp", "version": 5, "text": "123456789"
        }});
        let (sent, state, _) = tell("textDocument/didOpen", open);
        assert_eq!(sent["textDocument"]["text"], "");
        assert_eq!(state, Some((uri.to_string(), true)));
    }
}
