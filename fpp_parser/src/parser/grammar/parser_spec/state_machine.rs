//! The tests of the productions of `grammar/state_machine.rs`

use super::*;

#[test]
fn def_state_machine_ok() {
    parse_all_ok(
        |p| p.def_state_machine(),
        &[
            "state machine M",
            "state machine M {
          constant c = 0
          type T
          type X = T
          array A = [3] U32
          struct S { x: U32 }
          enum E { A, B }
          action a
          signal s
          guard g
          initial enter S
          state S {
            on g enter T
          }
          state T
        }",
        ],
    );
}
