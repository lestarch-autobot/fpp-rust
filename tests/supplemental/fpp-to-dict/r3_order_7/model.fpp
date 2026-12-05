dictionary constant q7_x = -500
dictionary constant q6_Y = 1.1e-14
dictionary constant q5_x = "s2"
dictionary enum q4_Y: U64 { A = 3, B = 4 } default B
dictionary struct q3_x { a: [1] U8, b: string size 5, c: F32 format "{.4f}" }
dictionary constant q2_Y = 95
dictionary constant q1_x = 6.6e-9
array T0_0 = [1] U8
struct T2_1 { m1: T0_0, a: bool }
type T4_2 = T2_1
enum T6_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
array T1_4 = [2] T6_3
struct T3_5 { m5: T1_4, a: bool }
type T5_6 = T3_5
module M {
active component C {
  include "comp_ports.inc"
  sync command K7(a: T0_0) opcode 21
  event E7(a: T0_0) severity activity high id 21 format "{}" throttle 1
  telemetry t7: T0_0 id 21
  param p7: U8 default 0 id 21 set opcode 42 save opcode 43
  product record r7: T0_0 id 21
  product container k7 id 21
  async command K6(a: T2_1) opcode 18
  event E6(a: T2_1) severity warning low id 18 format "{}"
  telemetry t6: T2_1 id 18 update on change
  param p6: U16 default 1 id 18 set opcode 40 save opcode 41
  product record r6: T2_1 array id 18
  product container k6 id 18 default priority 1
  sync command K5(a: T4_2) opcode 15
  event E5(a: T4_2) severity fatal id 15 format "{}"
  telemetry t5: T4_2 id 15
  param p5: U32 default 2 id 15 set opcode 38 save opcode 39
  product record r5: T4_2 id 15
  product container k5 id 15
  async command K4(a: T6_3) opcode 12
  event E4(a: T6_3) severity diagnostic id 12 format "{}" throttle 4
  telemetry t4: T6_3 id 12 update on change
  param p4: U64 default 3 id 12 set opcode 36 save opcode 37
  product record r4: T6_3 array id 12
  product container k4 id 12 default priority 3
  sync command K3(a: T1_4) opcode 9
  event E3(a: T1_4) severity command id 9 format "{}"
  telemetry t3: T1_4 id 9
  param p3: U8 default 4 id 9 set opcode 34 save opcode 35
  product record r3: T1_4 id 9
  product container k3 id 9
  async command K2(a: T3_5) opcode 6
  event E2(a: T3_5) severity activity high id 6 format "{}"
  telemetry t2: T3_5 id 6 update on change
  param p2: U16 default 5 id 6 set opcode 32 save opcode 33
  product record r2: T3_5 array id 6
  product container k2 id 6 default priority 5
  sync command K1(a: T5_6) opcode 3
  event E1(a: T5_6) severity warning low id 3 format "{}" throttle 7
  telemetry t1: T5_6 id 3
  param p1: U32 default 6 id 3 set opcode 30 save opcode 31
  product record r1: T5_6 id 3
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
    packet P7 id 14 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P6 id 12 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P5 id 10 group 2 { M.c2.t5, M.c0.t3, M.c1.t4 }
    packet P4 id 8 group 3 { M.c2.t6, M.c0.t4, M.c1.t5 }
    packet P3 id 6 group 0 { M.c2.t7, M.c0.t5, M.c1.t6 }
    packet P2 id 4 group 1 { M.c2.t1, M.c0.t6, M.c1.t7 }
    packet P1 id 2 group 2 { M.c2.t2, M.c0.t7, M.c1.t1 }
  }
}
