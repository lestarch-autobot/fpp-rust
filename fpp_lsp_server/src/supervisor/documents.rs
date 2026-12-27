//! The documents the client has open, as the supervisor follows them: a
//! worker that replaces another gets them opened again.
//!
//! The edits of the client are applied here, on a thread of their own
//! ([`follow`]): the loop of the supervisor, which enforces the bounds, only
//! takes the result.

use crate::lsp::capabilities::{ClientCapabilities, PositionEncoding};
use crate::lsp::utils::apply_document_changes;
use crossbeam_channel::{Receiver, Sender};
use lsp_server::{Message, Notification};
use lsp_types::notification::{
    DidChangeTextDocument, DidCloseTextDocument, DidOpenTextDocument, Notification as _,
};
use lsp_types::request::{Initialize, Request as _};
use lsp_types::{
    DidChangeTextDocumentParams, DidCloseTextDocumentParams, DidOpenTextDocumentParams,
    TextDocumentItem,
};
use std::collections::BTreeMap;
use std::sync::Arc;

/// The most text of open documents the supervisor keeps, in bytes. A
/// document that does not fit is not analyzed.
const MAX_OPEN_BYTES: usize = 8 * fpp_fs::MAX_FILE_BYTES as usize;

/// The longest URI of a document that is opened, in bytes: a path of the
/// longest length the systems of the tools take (4096), with every byte
/// percent-encoded, and room for the scheme. A longer one is not opened.
pub(crate) const MAX_URI_BYTES: usize = 3 * 4096 + 64;

/// The most that is kept of the `languageId` of a document, in bytes. No
/// tool reads it.
pub(crate) const MAX_LANGUAGE_BYTES: usize = 256;

/// The most the open documents are charged beyond their texts, in bytes. A
/// document that does not fit is not opened.
const MAX_CHARGE_BYTES: usize = 64 << 20;

/// What a document is charged beyond its text: the supervisor and the
/// thread that follows the edits each keep it under its URI, and each
/// worker that replaces another is sent it
fn charge_of(item: &TextDocumentItem) -> usize {
    const TABLES: usize = 512;
    TABLES + 3 * item.uri.as_str().len() + 2 * item.language_id.len()
}

/// What is received from the client
pub(crate) enum FromClient {
    Message(Message),
    /// The answer to a frame that held no message
    Rejection(Vec<u8>),
}

impl crate::transport::Incoming for FromClient {
    fn message(message: Message) -> Self {
        FromClient::Message(message)
    }

    /// The supervisor sends it: the thread that reads the client never
    /// waits for the client to read
    fn rejection(answer: Vec<u8>) -> Result<Self, Vec<u8>> {
        Ok(FromClient::Rejection(answer))
    }
}

/// A message of the client, and what it does to the open documents
pub(crate) struct ClientEvent {
    /// The message as the worker is to get it. The parameters of a
    /// notification that opens or changes a document are empty: the worker
    /// gets the document of `document`
    pub(crate) message: Message,
    /// The document the message opens, changes or closes
    pub(crate) document: Option<Change>,
    /// The message is none: the answer to a frame that held no message
    pub(crate) rejection: Option<Vec<u8>>,
}

/// The state of a document after a message of the client
pub(crate) struct Change {
    pub(crate) uri: String,
    /// The document as the worker is to see it; `None` when it was closed
    pub(crate) document: Option<Arc<TextDocumentItem>>,
    /// Why the worker has the document with an empty text, if it does
    pub(crate) unread: Option<Unread>,
}

/// Why a document is not analyzed
#[derive(Clone, Copy, Debug, PartialEq)]
pub(crate) enum Unread {
    /// It is larger than a file may be
    Large,
    /// The open documents together are larger than the supervisor keeps; the
    /// text of this one was dropped
    Dropped,
}

impl Unread {
    pub(crate) fn message(self) -> String {
        match self {
            Unread::Large => format!(
                "the document is larger than {} bytes: it is not analyzed",
                fpp_fs::MAX_FILE_BYTES
            ),
            Unread::Dropped => format!(
                "the open documents are larger than {MAX_OPEN_BYTES} bytes together: this one \
                 is not analyzed until it is opened again"
            ),
        }
    }
}

/// An open document
struct Document {
    /// With the whole text, whatever its length, unless that was dropped
    item: Arc<TextDocumentItem>,
    dropped: bool,
}

pub(crate) struct Documents {
    encoding: PositionEncoding,
    open: BTreeMap<String, Document>,
    /// The bytes of the texts that are kept
    kept: usize,
    /// What the documents are charged beyond their texts ([`charge_of`]),
    /// at most [`MAX_CHARGE_BYTES`]
    charged: usize,
    large: usize,
    most: usize,
}

impl Default for Documents {
    fn default() -> Self {
        Documents {
            encoding: ClientCapabilities::new(Default::default()).negotiated_encoding(),
            open: BTreeMap::new(),
            kept: 0,
            charged: 0,
            large: fpp_fs::MAX_FILE_BYTES as usize,
            most: MAX_OPEN_BYTES,
        }
    }
}

impl Documents {
    /// Reads the position encoding from the parameters of `initialize`: the
    /// one the worker negotiates from the same parameters.
    fn set_encoding(&mut self, initialize: &serde_json::Value) {
        let capabilities = initialize
            .get("capabilities")
            .and_then(|value| serde_json::from_value(value.clone()).ok())
            .unwrap_or_default();
        self.encoding = ClientCapabilities::new(capabilities).negotiated_encoding();
    }

    /// Follows a message of the client: the message for the worker, and the
    /// state of the document it is about.
    pub(crate) fn follow(&mut self, message: Message) -> ClientEvent {
        let (message, document) = match message {
            Message::Request(request) => {
                if request.method == Initialize::METHOD {
                    self.set_encoding(&request.params);
                }
                (Message::Request(request), None)
            }
            Message::Notification(notification) => {
                let (notification, document) = self.notification(notification);
                (Message::Notification(notification), document)
            }
            response => (response, None),
        };
        ClientEvent {
            message,
            document,
            rejection: None,
        }
    }

    fn notification(&mut self, mut notification: Notification) -> (Notification, Option<Change>) {
        let params = std::mem::take(&mut notification.params);
        let uri = match notification.method.as_str() {
            DidOpenTextDocument::METHOD => {
                let Ok(open) = serde_json::from_value::<DidOpenTextDocumentParams>(params) else {
                    return (notification, None);
                };
                let mut item = open.text_document;
                let uri = item.uri.as_str().to_string();
                self.close(&uri);
                let end = (0..=MAX_LANGUAGE_BYTES.min(item.language_id.len()))
                    .rev()
                    .find(|end| item.language_id.is_char_boundary(*end));
                item.language_id.truncate(end.unwrap_or(0));
                if uri.len() > MAX_URI_BYTES || self.charged + charge_of(&item) > MAX_CHARGE_BYTES {
                    // Not opened: the worker is not told of it, and what the
                    // client says of it later is about a document that is
                    // not open
                    fpp_core::error_line!(
                        "fpp_lsp_server: a document is not opened: its URI is longer than \
                         {MAX_URI_BYTES} bytes, or too many documents are open"
                    );
                    return (notification, None);
                }
                self.keep(uri.clone(), item);
                uri
            }
            DidChangeTextDocument::METHOD => {
                let Ok(change) = serde_json::from_value::<DidChangeTextDocumentParams>(params)
                else {
                    return (notification, None);
                };
                let uri = change.text_document.uri.as_str().to_string();
                let Some(document) = self.close(&uri) else {
                    // The worker says what it thinks of this
                    notification.params = serde_json::json!(change);
                    return (notification, None);
                };
                let whole = change.content_changes.iter().any(|it| it.range.is_none());
                let mut item = Arc::unwrap_or_clone(document.item);
                item.version = change.text_document.version;
                if document.dropped && !whole {
                    // The text the changes apply to is gone
                    self.charged += charge_of(&item);
                    let item = Arc::new(item);
                    let dropped = true;
                    self.open.insert(uri.clone(), Document { item, dropped });
                } else {
                    let text = std::mem::take(&mut item.text);
                    item.text = apply_document_changes(self.encoding, text, change.content_changes);
                    self.keep(uri.clone(), item);
                }
                uri
            }
            DidCloseTextDocument::METHOD => {
                if let Ok(close) =
                    serde_json::from_value::<DidCloseTextDocumentParams>(params.clone())
                {
                    let uri = close.text_document.uri.as_str().to_string();
                    notification.params = params;
                    let change = self.close(&uri).map(|_| Change {
                        uri,
                        document: None,
                        unread: None,
                    });
                    return (notification, change);
                }
                notification.params = params;
                return (notification, None);
            }
            _ => {
                notification.params = params;
                return (notification, None);
            }
        };
        // The worker is given the whole text it is to have, which the
        // supervisor shares with it: the parameters stay empty here. It need
        // not repeat the work, and never has the text of an unread document
        let Some(document) = self.open.get(&uri) else {
            return (notification, None);
        };
        let unread = self.unread(document);
        let seen = match unread {
            None => Arc::clone(&document.item),
            Some(_) => Arc::new(TextDocumentItem {
                text: String::new(),
                ..TextDocumentItem::clone(&document.item)
            }),
        };
        let change = Change {
            uri,
            document: Some(seen),
            unread,
        };
        (notification, Some(change))
    }

    fn unread(&self, document: &Document) -> Option<Unread> {
        if document.dropped {
            Some(Unread::Dropped)
        } else if document.item.text.len() > self.large {
            Some(Unread::Large)
        } else {
            None
        }
    }

    /// Opens a document; its text is dropped if the texts together would be
    /// more than the supervisor keeps
    fn keep(&mut self, uri: String, mut item: TextDocumentItem) {
        let dropped = self.kept + item.text.len() > self.most;
        if dropped {
            item.text = String::new();
        }
        // What is kept is what is charged: a string that was cut or grown
        // holds more than its length
        item.text.shrink_to_fit();
        item.language_id.shrink_to_fit();
        self.kept += item.text.len();
        self.charged += charge_of(&item);
        let item = Arc::new(item);
        self.open.insert(uri, Document { item, dropped });
    }

    fn close(&mut self, uri: &str) -> Option<Document> {
        let document = self.open.remove(uri)?;
        self.kept -= document.item.text.len();
        self.charged -= charge_of(&document.item);
        Some(document)
    }
}

/// Follows the messages of the client on a thread of its own. The channel
/// holds nothing: a message is read from the client when the supervisor
/// takes the one before it.
pub(crate) fn follow(messages: Receiver<FromClient>) -> std::io::Result<Receiver<ClientEvent>> {
    let (events, followed) = crossbeam_channel::bounded(0);
    crate::transport::spawn(move || follow_messages(messages, events))?;
    Ok(followed)
}

fn follow_messages(messages: Receiver<FromClient>, events: Sender<ClientEvent>) {
    let mut documents = Documents::default();
    for message in messages {
        let message = match message {
            FromClient::Message(message) => message,
            FromClient::Rejection(answer) => {
                let event = ClientEvent {
                    message: Message::Notification(Notification::new(String::new(), ())),
                    document: None,
                    rejection: Some(answer),
                };
                if events.send(event).is_err() {
                    return;
                }
                continue;
            }
        };
        // A defect here must not end the server: the message is passed on
        // as it is, and the worker says what it thinks of it
        let kept = match &message {
            Message::Notification(notification) => Some(notification.clone()),
            _ => None,
        };
        let followed =
            std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| documents.follow(message)));
        let event = match (followed, kept) {
            (Ok(event), _) => event,
            (Err(_), Some(notification)) => {
                fpp_core::error_line!(
                    "fpp_lsp_server: a defect in following the documents of the client"
                );
                documents = Documents::default();
                let message = Message::Notification(notification);
                ClientEvent {
                    message,
                    document: None,
                    rejection: None,
                }
            }
            (Err(_), None) => continue,
        };
        if events.send(event).is_err() {
            return;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::{Value, json};

    const URI: &str = "file:///a.fpp";

    fn tell(documents: &mut Documents, method: &str, params: Value) -> (Value, Option<Change>) {
        let message = Message::Notification(Notification::new(method.to_string(), params));
        let event = documents.follow(message);
        let Message::Notification(notification) = event.message else {
            panic!("a notification stays one");
        };
        (notification.params, event.document)
    }

    fn open(version: i32, text: &str) -> Value {
        json!({ "textDocument": {
            "uri": URI, "languageId": "fpp", "version": version, "text": text
        }})
    }

    fn insert(version: i32, text: &str) -> Value {
        let at = json!({ "line": 0, "character": 0 });
        json!({
            "textDocument": { "uri": URI, "version": version },
            "contentChanges": [{ "range": { "start": at, "end": at }, "text": text }],
        })
    }

    fn whole(version: i32, text: &str) -> Value {
        json!({
            "textDocument": { "uri": URI, "version": version },
            "contentChanges": [{ "text": text }],
        })
    }

    /// The text and the version the worker has, and why it is unread
    fn seen(change: Option<Change>) -> (String, i32, Option<Unread>) {
        let change = change.expect("the document changed");
        let document = change.document.expect("the document is open");
        (document.text.clone(), document.version, change.unread)
    }

    #[test]
    fn open_documents_are_followed_through_edits() {
        let mut documents = Documents::default();
        let (sent, change) = tell(
            &mut documents,
            "textDocument/didOpen",
            open(1, "constant a = 1\n"),
        );
        assert_eq!(sent, Value::Null);
        assert_eq!(seen(change), ("constant a = 1\n".to_string(), 1, None));

        let range = json!({
            "start": { "line": 0, "character": 13 }, "end": { "line": 0, "character": 14 }
        });
        let edit = json!({
            "textDocument": { "uri": URI, "version": 2 },
            "contentChanges": [{ "range": range, "text": "22" }],
        });
        // The worker is told the result, not the edit
        let (sent, change) = tell(&mut documents, "textDocument/didChange", edit);
        assert_eq!(sent, Value::Null);
        assert_eq!(seen(change), ("constant a = 22\n".to_string(), 2, None));

        // Not a document event, one that cannot be read, one for a document
        // that is not open: passed on as they are
        for (method, params) in [
            ("workspace/didChangeWatchedFiles", json!({})),
            ("textDocument/didChange", json!([])),
            ("textDocument/didOpen", json!({ "textDocument": 1 })),
        ] {
            let (_, change) = tell(&mut documents, method, params);
            assert!(change.is_none(), "{method}");
        }
        let mut other = insert(3, "x");
        other["textDocument"]["uri"] = json!("file:///b.fpp");
        let (sent, change) = tell(&mut documents, "textDocument/didChange", other.clone());
        assert!(change.is_none());
        assert_eq!(sent["contentChanges"], other["contentChanges"]);

        let close = json!({ "textDocument": { "uri": URI } });
        let (sent, change) = tell(&mut documents, "textDocument/didClose", close.clone());
        assert_eq!(sent, close);
        assert!(change.is_some_and(|change| change.document.is_none()));
        assert_eq!(documents.kept, 0);
        // Closed twice
        assert!(
            tell(&mut documents, "textDocument/didClose", close)
                .1
                .is_none()
        );
    }

    #[test]
    fn a_document_over_the_limit_is_empty_for_the_worker() {
        let mut documents = Documents {
            large: 8,
            ..Documents::default()
        };
        let (_, change) = tell(&mut documents, "textDocument/didOpen", open(1, "12345678"));
        assert_eq!(seen(change), ("12345678".to_string(), 1, None));

        // One byte more: the worker gets an empty text
        let (_, change) = tell(&mut documents, "textDocument/didChange", insert(2, "0"));
        assert_eq!(seen(change), (String::new(), 2, Some(Unread::Large)));
        let (_, change) = tell(&mut documents, "textDocument/didChange", insert(3, "0"));
        assert_eq!(seen(change), (String::new(), 3, Some(Unread::Large)));

        // Small again, by an edit: the worker gets the whole text
        let range = json!({
            "start": { "line": 0, "character": 0 }, "end": { "line": 0, "character": 7 }
        });
        let shrink = json!({
            "textDocument": { "uri": URI, "version": 4 },
            "contentChanges": [{ "range": range, "text": "" }],
        });
        let (_, change) = tell(&mut documents, "textDocument/didChange", shrink);
        assert_eq!(seen(change), ("678".to_string(), 4, None));

        // Opened too large
        let (_, change) = tell(&mut documents, "textDocument/didOpen", open(5, "123456789"));
        assert_eq!(seen(change), (String::new(), 5, Some(Unread::Large)));
    }

    #[test]
    fn the_texts_together_are_bounded() {
        let mut documents = Documents {
            most: 10,
            ..Documents::default()
        };
        let uri = |name: &str| format!("file:///{name}.fpp");
        let open_as = |name: &str, text: &str| {
            let mut params = open(1, text);
            params["textDocument"]["uri"] = json!(uri(name));
            params
        };
        let (_, change) = tell(
            &mut documents,
            "textDocument/didOpen",
            open_as("a", "123456"),
        );
        assert_eq!(seen(change).2, None);
        // Does not fit: dropped, and edits of it are lost
        let (_, change) = tell(
            &mut documents,
            "textDocument/didOpen",
            open_as("b", "12345"),
        );
        assert_eq!(seen(change), (String::new(), 1, Some(Unread::Dropped)));
        assert_eq!(documents.kept, 6);
        let mut edit = insert(2, "x");
        edit["textDocument"]["uri"] = json!(uri("b"));
        let (_, change) = tell(&mut documents, "textDocument/didChange", edit);
        assert_eq!(seen(change), (String::new(), 2, Some(Unread::Dropped)));
        // The whole text, and it fits now
        let mut replace = whole(3, "1234");
        replace["textDocument"]["uri"] = json!(uri("b"));
        let (_, change) = tell(&mut documents, "textDocument/didChange", replace);
        assert_eq!(seen(change), ("1234".to_string(), 3, None));
        assert_eq!(documents.kept, 10);
        // An edit that makes a kept document too much
        let mut edit = insert(4, "x");
        edit["textDocument"]["uri"] = json!(uri("b"));
        let (_, change) = tell(&mut documents, "textDocument/didChange", edit);
        assert_eq!(seen(change), (String::new(), 4, Some(Unread::Dropped)));
        assert_eq!(documents.kept, 6);
        // Closing gives the room back
        let close = json!({ "textDocument": { "uri": uri("a") } });
        tell(&mut documents, "textDocument/didClose", close);
        assert_eq!(documents.kept, 0);
        let (_, change) = tell(
            &mut documents,
            "textDocument/didOpen",
            open_as("b", "1234567890"),
        );
        assert_eq!(seen(change).2, None);
    }
}
