dictionary constant q4_x = -500
dictionary constant q3_Y = 1.1e-14
dictionary constant q2_x = "s2"
dictionary enum q1_Y: U64 { A = 3, B = 4 } default B
array T0_0 = [1] U8
struct T1_1 { m1: T0_0, a: bool }
type T2_2 = T1_1
enum T3_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
module M {
active component C {
  include "comp_ports.inc"
  sync command K4(a: T0_0) opcode 12
  event E4(a: T0_0) severity activity high id 12 format "{}" throttle 1
  telemetry t4: T0_0 id 12
  param p4: U8 default 0 id 12 set opcode 24 save opcode 25
  product record r4: T0_0 id 12
  product container k4 id 12
  async command K3(a: T1_1) opcode 9
  event E3(a: T1_1) severity warning low id 9 format "{}"
  telemetry t3: T1_1 id 9 update on change
  param p3: U16 default 1 id 9 set opcode 22 save opcode 23
  product record r3: T1_1 array id 9
  product container k3 id 9 default priority 1
  sync command K2(a: T2_2) opcode 6
  event E2(a: T2_2) severity fatal id 6 format "{}"
  telemetry t2: T2_2 id 6
  param p2: U32 default 2 id 6 set opcode 20 save opcode 21
  product record r2: T2_2 id 6
  product container k2 id 6
  async command K1(a: T3_3) opcode 3
  event E1(a: T3_3) severity diagnostic id 3 format "{}" throttle 4
  telemetry t1: T3_3 id 3 update on change
  param p1: U64 default 3 id 3 set opcode 18 save opcode 19
  product record r1: T3_3 array id 3
  product container k1 id 3 default priority 3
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
    packet P4 id 8 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P3 id 6 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P2 id 4 group 2 { M.c2.t1, M.c0.t3, M.c1.t4 }
    packet P1 id 2 group 3 { M.c2.t2, M.c0.t4, M.c1.t1 }
  }
}
