dictionary constant q3_x = -500
dictionary constant q2_Y = 1.1e-14
dictionary constant q1_x = "s2"
array T0_0 = [1] U8
struct T1_1 { m1: T0_0, a: bool }
type T2_2 = T1_1
module M {
active component C {
  include "comp_ports.inc"
  sync command K3(a: T0_0) opcode 9
  event E3(a: T0_0) severity activity high id 9 format "{}" throttle 1
  telemetry t3: T0_0 id 9
  param p3: U8 default 0 id 9 set opcode 18 save opcode 19
  product record r3: T0_0 id 9
  product container k3 id 9
  async command K2(a: T1_1) opcode 6
  event E2(a: T1_1) severity warning low id 6 format "{}"
  telemetry t2: T1_1 id 6 update on change
  param p2: U16 default 1 id 6 set opcode 16 save opcode 17
  product record r2: T1_1 array id 6
  product container k2 id 6 default priority 1
  sync command K1(a: T2_2) opcode 3
  event E1(a: T2_2) severity fatal id 3 format "{}"
  telemetry t1: T2_2 id 3
  param p1: U32 default 2 id 3 set opcode 14 save opcode 15
  product record r1: T2_2 id 3
  product container k1 id 3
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
    packet P3 id 6 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P2 id 4 group 1 { M.c2.t1, M.c0.t2, M.c1.t3 }
    packet P1 id 2 group 2 { M.c2.t2, M.c0.t3, M.c1.t1 }
  }
}
