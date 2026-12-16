//! What the request handlers share: one module per subject, all of them
//! under the names of this one

mod completion;
mod hover;
mod ports;
mod position;
mod state_machine;
mod target;

pub use completion::*;
pub use hover::*;
pub use ports::*;
pub use position::*;
pub(crate) use state_machine::*;
pub(crate) use target::*;

use serde::de::DeserializeOwned;

pub fn from_json<T: DeserializeOwned>(
    what: &'static str,
    json: &serde_json::Value,
) -> anyhow::Result<T> {
    serde_json::from_value(json.clone())
        .map_err(|e| anyhow::format_err!("Failed to deserialize {what}: {e}; {json}"))
}
