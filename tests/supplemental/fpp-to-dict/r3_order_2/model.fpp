dictionary constant q2_x = -500
dictionary constant q1_Y = 1.1e-14
array T0_0 = [1] U8
struct T1_1 { m1: T0_0, a: bool }
module M {
active component C {
  include "comp_ports.inc"
  sync command K2(a: T0_0) opcode 6
  event E2(a: T0_0) severity activity high id 6 format "{}" throttle 1
  telemetry t2: T0_0 id 6
  param p2: U8 default 0 id 6 set opcode 12 save opcode 13
  product record r2: T0_0 id 6
  product container k2 id 6
  async command K1(a: T1_1) opcode 3
  event E1(a: T1_1) severity warning low id 3 format "{}"
  telemetry t1: T1_1 id 3 update on change
  param p1: U16 default 1 id 3 set opcode 10 save opcode 11
  product record r1: T1_1 array id 3
  product container k1 id 3 default priority 1
}
instance c2: C base id 196608 queue size 10 stack size 1024 priority 1
instance c1: C base id 131072 queue size 10 stack size 1024 priority 1
instance c0: C base id 65536 queue size 10 stack size 1024 priority 1
}
deployment topology T {
  instance M.c1
  instance M.c0
  instance M.c2
  telemetry packets PS {
    packet P2 id 4 group 0 { M.c2.t1, M.c0.t1, M.c1.t2 }
    packet P1 id 2 group 1 { M.c2.t2, M.c0.t2, M.c1.t1 }
  }
}
