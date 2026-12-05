module M {
  include "a.fppi"
  constant c = [1, 2, 3]
  include "a2.fppi"
}
active component C {
  include "b.fppi"
  async command K(a: U32, b: string size 3) opcode 0x10
  include "b.fppi"
}
topology T { include "t.fppi" }
state machine S { include "s.fppi" }
