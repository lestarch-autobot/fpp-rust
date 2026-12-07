//! The faults the tests of the supervisor ask for (`--fault-injection`): what
//! a defect or an expensive analysis does to the server, on demand.

use crate::dispatcher::InvalidParams;
use crate::global_state::GlobalState;
use crate::lsp_ext::{FaultKind, FaultParams};
use anyhow::Result;

pub fn handle_fault(state: &mut GlobalState, params: FaultParams) -> Result<()> {
    if !state.fault_injection {
        let message = "the server was not started with --fault-injection";
        return Err(InvalidParams(message.to_string()).into());
    }
    match params.kind {
        FaultKind::Hang => loop {
            std::thread::park();
        },
        FaultKind::Grow => {
            let mut held = Vec::new();
            loop {
                held.push(vec![1u8; 1 << 20]);
            }
        }
        FaultKind::Panic => panic!("fault injection"),
        FaultKind::Exit => std::process::exit(3),
    }
}
