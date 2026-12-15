//! The messages of a worker as the supervisor holds them: the bytes the
//! worker wrote, and the few fields the supervisor acts on.
//!
//! An answer of a worker can be large (the tokens of a whole document), and
//! as a JSON value it would be many times its text. The supervisor passes it
//! on and does not look into it, so it is never made into one.

use super::queue::Weight;
use crate::transport::Outgoing;
use lsp_server::{Message, RequestId};
use lsp_types::notification::{Notification as _, PublishDiagnostics};
use serde::Deserialize;
use serde_json::value::RawValue;
use std::io::{self, Write};

/// A message of a worker
pub(crate) enum FromWorker {
    /// An answer to `id`, as the client is to get it
    Response { id: RequestId, frame: Box<[u8]> },
    /// A request to the client
    Request {
        id: RequestId,
        method: String,
        params: Option<Box<RawValue>>,
    },
    Notification {
        /// Of `textDocument/publishDiagnostics`: the document, and whether
        /// it has none
        diagnostics: Option<(String, bool)>,
        frame: Box<[u8]>,
    },
    /// It starts a task, or has ended one (`crate::lsp_ext::Working`)
    Working(bool),
    /// Something that is no message, or one that is too long: why
    Problem(String),
}

#[derive(Deserialize)]
struct Envelope<'a> {
    id: Option<RequestId>,
    method: Option<String>,
    #[serde(borrow)]
    params: Option<&'a RawValue>,
    #[serde(borrow)]
    result: Option<&'a RawValue>,
    #[serde(borrow)]
    error: Option<&'a RawValue>,
}

#[derive(Deserialize)]
struct Published<'a> {
    uri: String,
    #[serde(borrow)]
    diagnostics: Option<&'a RawValue>,
}

impl FromWorker {
    /// Reads the content of a frame of a worker
    pub(crate) fn read(content: Vec<u8>) -> FromWorker {
        let envelope = match serde_json::from_slice::<Envelope>(&content) {
            Ok(envelope) => envelope,
            Err(error) => return FromWorker::Problem(format!("not a message: {error}")),
        };
        match (envelope.id, envelope.method) {
            (Some(id), Some(method)) => FromWorker::Request {
                id,
                method,
                params: envelope.params.map(RawValue::to_owned),
            },
            (Some(id), None) => {
                let frame = match envelope.result.is_some() || envelope.error.is_some() {
                    true => content.into(),
                    // `lsp-server` leaves a result that is `null` out, and
                    // the protocol requires one of the two
                    false => {
                        let id = serde_json::to_string(&id).unwrap_or_default();
                        let answer = format!(r#"{{"jsonrpc":"2.0","id":{id},"result":null}}"#);
                        answer.into_bytes().into()
                    }
                };
                FromWorker::Response { id, frame }
            }
            (None, Some(method)) if method == crate::lsp_ext::Working::METHOD => {
                FromWorker::Working(envelope.params.is_some_and(|params| params.get() == "true"))
            }
            (None, Some(method)) => {
                let published = (method == PublishDiagnostics::METHOD)
                    .then_some(envelope.params)
                    .flatten()
                    .and_then(|params| serde_json::from_str::<Published>(params.get()).ok());
                let diagnostics = published.map(|published| {
                    let list = published.diagnostics.map_or("", |list| list.get());
                    let empty = !list.bytes().any(|byte| byte == b'{');
                    (published.uri, empty)
                });
                FromWorker::Notification {
                    diagnostics,
                    frame: content.into(),
                }
            }
            (None, None) => FromWorker::Problem("neither an id nor a method".to_string()),
        }
    }
}

/// Something for the client
pub(crate) enum ToClient {
    /// Of the supervisor itself
    Message(Message),
    /// The content of a frame, as a worker wrote it
    Frame(Box<[u8]>),
}

impl From<Message> for ToClient {
    fn from(message: Message) -> Self {
        ToClient::Message(message)
    }
}

impl Weight for ToClient {
    fn weight(&self) -> usize {
        match self {
            ToClient::Message(message) => message.weight(),
            ToClient::Frame(frame) => frame.len(),
        }
    }
}

impl Outgoing for ToClient {
    fn write_frame(self, output: &mut impl Write) -> io::Result<()> {
        match self {
            ToClient::Message(message) => message.write(output),
            ToClient::Frame(frame) => {
                write!(output, "Content-Length: {}\r\n\r\n", frame.len())?;
                output.write_all(&frame)?;
                output.flush()
            }
        }
    }
}

/// The request of a worker, for the client under the identifier `id`
pub(crate) fn request(id: &RequestId, method: &str, params: Option<&RawValue>) -> ToClient {
    #[derive(serde::Serialize)]
    struct Request<'a> {
        jsonrpc: &'static str,
        id: &'a RequestId,
        method: &'a str,
        #[serde(skip_serializing_if = "Option::is_none")]
        params: Option<&'a RawValue>,
    }
    let request = Request {
        jsonrpc: "2.0",
        id,
        method,
        params,
    };
    // A request of these fields is always written
    ToClient::Frame(serde_json::to_vec(&request).unwrap_or_default().into())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn read(text: &str) -> FromWorker {
        FromWorker::read(text.as_bytes().to_vec())
    }

    fn text(frame: &[u8]) -> &str {
        std::str::from_utf8(frame).unwrap()
    }

    #[test]
    fn an_answer_is_passed_on_as_it_was_written() {
        let written = r#"{"jsonrpc":"2.0","id":7,"result":{"data":[1,2,3]}}"#;
        match read(written) {
            FromWorker::Response { id, frame } => {
                assert_eq!(id, RequestId::from(7));
                assert_eq!(text(&frame), written);
            }
            _ => panic!("not a response"),
        }
        let failed = r#"{"jsonrpc":"2.0","id":"a","error":{"code":-32603,"message":"m"}}"#;
        assert!(
            matches!(read(failed), FromWorker::Response { frame, .. } if text(&frame) == failed)
        );
    }

    #[test]
    fn an_answer_without_a_result_has_the_result_null() {
        for written in [r#"{"jsonrpc":"2.0","id":7}"#, r#"{"id":7,"result":null}"#] {
            match read(written) {
                FromWorker::Response { frame, .. } => {
                    assert_eq!(text(&frame), r#"{"jsonrpc":"2.0","id":7,"result":null}"#);
                }
                _ => panic!("not a response"),
            }
        }
    }

    #[test]
    fn diagnostics_are_told_from_none() {
        let published = |list: &str| {
            let written = format!(
                r#"{{"jsonrpc":"2.0","method":"textDocument/publishDiagnostics","params":{{"uri":"file:///a.fpp","diagnostics":{list}}}}}"#
            );
            match read(&written) {
                FromWorker::Notification { diagnostics, frame } => {
                    assert_eq!(text(&frame), written);
                    diagnostics
                }
                _ => panic!("not a notification"),
            }
        };
        let uri = "file:///a.fpp".to_string();
        assert_eq!(published("[]"), Some((uri.clone(), true)));
        assert_eq!(published("[ ]"), Some((uri.clone(), true)));
        assert_eq!(published(r#"[{"message":"m"}]"#), Some((uri, false)));
        let other = r#"{"jsonrpc":"2.0","method":"window/logMessage","params":{"uri":"u"}}"#;
        assert!(matches!(
            read(other),
            FromWorker::Notification {
                diagnostics: None,
                ..
            }
        ));
    }

    #[test]
    fn a_request_gets_the_identifier_of_the_supervisor() {
        let written = r#"{"jsonrpc":"2.0","id":3,"method":"m","params":{"a":[1]}}"#;
        let FromWorker::Request { id, method, params } = read(written) else {
            panic!("not a request");
        };
        assert_eq!(id, RequestId::from(3));
        let ToClient::Frame(frame) = request(
            &RequestId::from("s/1".to_string()),
            &method,
            params.as_deref(),
        ) else {
            panic!("not a frame");
        };
        assert_eq!(
            text(&frame),
            r#"{"jsonrpc":"2.0","id":"s/1","method":"m","params":{"a":[1]}}"#
        );
    }

    #[test]
    fn what_is_no_message_is_a_problem() {
        for written in ["", "[1]", "{}", "{\"id\":{}}", "nonsense"] {
            assert!(matches!(read(written), FromWorker::Problem(_)), "{written}");
        }
    }
}
