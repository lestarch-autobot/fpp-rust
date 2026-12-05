dictionary constant q5_x = -500
dictionary constant q4_Y = 1.1e-14
dictionary constant q3_x = "s2"
dictionary enum q2_Y: U64 { A = 3, B = 4 } default B
dictionary struct q1_x { a: [1] U8, b: string size 5, c: F32 format "{.4f}" }
array T0_0 = [1] U8
struct T2_1 { m1: T0_0, a: bool }
type T4_2 = T2_1
enum T1_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
array T3_4 = [2] T1_3
module M {
active component C {
  include "comp_ports.inc"
  sync command K5(a: T0_0) opcode 15
  event E5(a: T0_0) severity activity high id 15 format "{}" throttle 1
  telemetry t5: T0_0 id 15
  param p5: U8 default 0 id 15 set opcode 30 save opcode 31
  product record r5: T0_0 id 15
  product container k5 id 15
  async command K4(a: T2_1) opcode 12
  event E4(a: T2_1) severity warning low id 12 format "{}"
  telemetry t4: T2_1 id 12 update on change
  param p4: U16 default 1 id 12 set opcode 28 save opcode 29
  product record r4: T2_1 array id 12
  product container k4 id 12 default priority 1
  sync command K3(a: T4_2) opcode 9
  event E3(a: T4_2) severity fatal id 9 format "{}"
  telemetry t3: T4_2 id 9
  param p3: U32 default 2 id 9 set opcode 26 save opcode 27
  product record r3: T4_2 id 9
  product container k3 id 9
  async command K2(a: T1_3) opcode 6
  event E2(a: T1_3) severity diagnostic id 6 format "{}" throttle 4
  telemetry t2: T1_3 id 6 update on change
  param p2: U64 default 3 id 6 set opcode 24 save opcode 25
  product record r2: T1_3 array id 6
  product container k2 id 6 default priority 3
  sync command K1(a: T3_4) opcode 3
  event E1(a: T3_4) severity command id 3 format "{}"
  telemetry t1: T3_4 id 3
  param p1: U8 default 4 id 3 set opcode 22 save opcode 23
  product record r1: T3_4 id 3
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
    packet P5 id 10 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P4 id 8 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P3 id 6 group 2 { M.c2.t5, M.c0.t3, M.c1.t4 }
    packet P2 id 4 group 3 { M.c2.t1, M.c0.t4, M.c1.t5 }
    packet P1 id 2 group 0 { M.c2.t2, M.c0.t5, M.c1.t1 }
  }
}
