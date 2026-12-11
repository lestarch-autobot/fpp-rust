//! What the supervisor holds for the client and for the worker until they
//! take it, with the memory it costs: the supervisor stops reading from the
//! one side while the other does not take what it is owed, so that its own
//! memory is bounded whatever the two of them do.
//!
//! The weights say which side fills the supervisor. They are about the
//! memory, not the memory: what the supervisor holds in all, the tables and
//! the allocator's own share included, is counted by the allocator
//! (`crate::memory`), and that count is what bounds it.

use lsp_server::{Message, Request, RequestId};
use lsp_types::TextDocumentItem;
use serde_json::Value;
use std::collections::VecDeque;
use std::io::{self, Write};
use std::sync::Arc;

/// Something for the worker. A request and the text of a document are
/// shared with the supervisor, which may have to send them again: they are
/// written by the thread that writes to the worker, not copied by the loop.
#[derive(Clone, Debug)]
pub(crate) enum ToWorker {
    Message(Message),
    Request(Arc<Request>),
    /// `textDocument/didOpen` of this document
    Open(Arc<TextDocumentItem>),
    /// `textDocument/didChange` of this document to this text
    Change(Arc<TextDocumentItem>),
}

impl ToWorker {
    /// Writes the message as an LSP frame
    pub(crate) fn write(self, output: &mut impl Write) -> io::Result<()> {
        let notification = |method: &str, params: serde_json::Value| serde_json::json!({ "jsonrpc": "2.0", "method": method, "params": params });
        let text = match self {
            ToWorker::Message(message) => return message.write(output),
            ToWorker::Request(request) => {
                return Message::Request(Arc::unwrap_or_clone(request)).write(output);
            }
            ToWorker::Open(document) => serde_json::to_vec(&notification(
                "textDocument/didOpen",
                serde_json::json!({ "textDocument": &*document }),
            )),
            ToWorker::Change(document) => serde_json::to_vec(&notification(
                "textDocument/didChange",
                serde_json::json!({
                    "textDocument": { "uri": &document.uri, "version": document.version },
                    "contentChanges": [{ "text": &document.text }],
                }),
            )),
        }?;
        write!(output, "Content-Length: {}\r\n\r\n", text.len())?;
        output.write_all(&text)?;
        output.flush()
    }
}

impl From<Message> for ToWorker {
    fn from(message: Message) -> Self {
        ToWorker::Message(message)
    }
}

/// The bytes a queue is charged for an element
pub(crate) trait Weight {
    fn weight(&self) -> usize;
}

impl Weight for Message {
    fn weight(&self) -> usize {
        const BASE: usize = 64;
        BASE + match self {
            Message::Request(request) => request.weight(),
            Message::Response(response) => {
                let error = response.error.as_ref();
                id_weight(&response.id)
                    + response.result.as_ref().map_or(0, value_weight)
                    + error.map_or(0, |error| {
                        error.message.len() + error.data.as_ref().map_or(0, value_weight)
                    })
            }
            Message::Notification(notification) => {
                notification.method.len() + value_weight(&notification.params)
            }
        }
    }
}

impl Weight for Request {
    fn weight(&self) -> usize {
        id_weight(&self.id) + self.method.len() + value_weight(&self.params)
    }
}

impl Weight for ToWorker {
    fn weight(&self) -> usize {
        match self {
            ToWorker::Message(message) => message.weight(),
            ToWorker::Request(request) => request.weight(),
            ToWorker::Open(document) | ToWorker::Change(document) => {
                document.text.len() + document.uri.as_str().len() + document.language_id.len()
            }
        }
    }
}

fn id_weight(id: &RequestId) -> usize {
    // The text of the identifier, which is what a long one costs
    id.to_string().len()
}

/// About the memory a JSON value holds: its text, and the size of a `Value`
/// for every node
fn value_weight(value: &Value) -> usize {
    const NODE: usize = std::mem::size_of::<Value>();
    let mut weight = 0;
    let mut rest = vec![value];
    while let Some(value) = rest.pop() {
        weight += NODE;
        match value {
            Value::String(text) => weight += text.len(),
            Value::Array(values) => rest.extend(values),
            Value::Object(fields) => {
                for (name, value) in fields {
                    weight += name.len() + NODE;
                    rest.push(value);
                }
            }
            Value::Null | Value::Bool(_) | Value::Number(_) => {}
        }
    }
    weight
}

/// A queue that knows the weight of what it holds
#[derive(Debug)]
pub(crate) struct Queue<T> {
    elements: VecDeque<(T, usize)>,
    weight: usize,
}

impl<T> Default for Queue<T> {
    fn default() -> Self {
        Queue {
            elements: VecDeque::new(),
            weight: 0,
        }
    }
}

impl<T: Weight> Queue<T> {
    pub(crate) fn push(&mut self, element: T) {
        let weight = element.weight();
        self.weight += weight;
        self.elements.push_back((element, weight));
    }
}

impl<T> Queue<T> {
    pub(crate) fn pop(&mut self) -> Option<T> {
        let (element, weight) = self.elements.pop_front()?;
        self.weight -= weight;
        if self.elements.is_empty() {
            // Give the memory of a burst back
            self.elements = VecDeque::new();
        }
        Some(element)
    }

    pub(crate) fn clear(&mut self) {
        *self = Queue::default();
    }

    pub(crate) fn is_empty(&self) -> bool {
        self.elements.is_empty()
    }

    pub(crate) fn weight(&self) -> usize {
        self.weight
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use lsp_server::Notification;
    use serde_json::json;

    #[test]
    fn a_queue_weighs_what_it_holds() {
        let mut queue = Queue::default();
        assert!(queue.is_empty() && queue.weight() == 0);
        let text = "x".repeat(10_000);
        queue.push(Message::Notification(Notification::new(
            "m".to_string(),
            json!({ "text": text, "list": [1, [2, { "deep": null }]] }),
        )));
        queue.push(Message::Notification(Notification::new(
            "m".to_string(),
            json!(null),
        )));
        let both = queue.weight();
        assert!((10_000..11_000).contains(&both), "{both}");
        assert!(queue.pop().is_some());
        assert!(queue.weight() < 200);
        assert!(queue.pop().is_some());
        assert!(queue.pop().is_none());
        assert_eq!(queue.weight(), 0);
    }
}
