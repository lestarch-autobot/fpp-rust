//! The kinds of messages on the queue of a component (`MessageType.scala`).

use std::fmt;

/// The kind of a message.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MessageType {
    /// A command.
    Command,
    /// A port invocation.
    Port,
    /// A state machine signal.
    StateMachine,
}

impl fmt::Display for MessageType {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        f.write_str(match self {
            MessageType::Command => "command",
            MessageType::Port => "async input port",
            MessageType::StateMachine => "state machine",
        })
    }
}
