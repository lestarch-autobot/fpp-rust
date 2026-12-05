dictionary constant q9_x = -500
dictionary constant q8_Y = 1.1e-14
dictionary constant q7_x = "s2"
dictionary enum q6_Y: U64 { A = 3, B = 4 } default B
dictionary struct q5_x { a: [1] U8, b: string size 5, c: F32 format "{.4f}" }
dictionary constant q4_Y = 95
dictionary constant q3_x = 6.6e-9
dictionary constant q2_Y = "s1"
dictionary enum q1_x: U8 { A = 8, B = 9 } default B
array T0_0 = [1] U8
struct T1_1 { m1: T0_0, a: bool }
type T2_2 = T1_1
enum T3_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
array T4_4 = [2] T3_3
struct T5_5 { m5: T4_4, a: bool }
type T6_6 = T5_5
enum T7_7 { C0 = 0, C1 = 8 }
array T8_8 = [3] T7_7
module M {
active component C {
  include "comp_ports.inc"
  sync command K9(a: T0_0) opcode 27
  event E9(a: T0_0) severity activity high id 27 format "{}" throttle 1
  telemetry t9: T0_0 id 27
  param p9: U8 default 0 id 27 set opcode 54 save opcode 55
  product record r9: T0_0 id 27
  product container k9 id 27
  async command K8(a: T1_1) opcode 24
  event E8(a: T1_1) severity warning low id 24 format "{}"
  telemetry t8: T1_1 id 24 update on change
  param p8: U16 default 1 id 24 set opcode 52 save opcode 53
  product record r8: T1_1 array id 24
  product container k8 id 24 default priority 1
  sync command K7(a: T2_2) opcode 21
  event E7(a: T2_2) severity fatal id 21 format "{}"
  telemetry t7: T2_2 id 21
  param p7: U32 default 2 id 21 set opcode 50 save opcode 51
  product record r7: T2_2 id 21
  product container k7 id 21
  async command K6(a: T3_3) opcode 18
  event E6(a: T3_3) severity diagnostic id 18 format "{}" throttle 4
  telemetry t6: T3_3 id 18 update on change
  param p6: U64 default 3 id 18 set opcode 48 save opcode 49
  product record r6: T3_3 array id 18
  product container k6 id 18 default priority 3
  sync command K5(a: T4_4) opcode 15
  event E5(a: T4_4) severity command id 15 format "{}"
  telemetry t5: T4_4 id 15
  param p5: U8 default 4 id 15 set opcode 46 save opcode 47
  product record r5: T4_4 id 15
  product container k5 id 15
  async command K4(a: T5_5) opcode 12
  event E4(a: T5_5) severity activity high id 12 format "{}"
  telemetry t4: T5_5 id 12 update on change
  param p4: U16 default 5 id 12 set opcode 44 save opcode 45
  product record r4: T5_5 array id 12
  product container k4 id 12 default priority 5
  sync command K3(a: T6_6) opcode 9
  event E3(a: T6_6) severity warning low id 9 format "{}" throttle 7
  telemetry t3: T6_6 id 9
  param p3: U32 default 6 id 9 set opcode 42 save opcode 43
  product record r3: T6_6 id 9
  product container k3 id 9
  async command K2(a: T7_7) opcode 6
  event E2(a: T7_7) severity fatal id 6 format "{}"
  telemetry t2: T7_7 id 6 update on change
  param p2: U64 default 7 id 6 set opcode 40 save opcode 41
  product record r2: T7_7 array id 6
  product container k2 id 6 default priority 7
  sync command K1(a: T8_8) opcode 3
  event E1(a: T8_8) severity diagnostic id 3 format "{}"
  telemetry t1: T8_8 id 3
  param p1: U8 default 8 id 3 set opcode 38 save opcode 39
  product record r1: T8_8 id 3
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
    packet P9 id 18 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P8 id 16 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P7 id 14 group 2 { M.c2.t5, M.c0.t3, M.c1.t4 }
    packet P6 id 12 group 3 { M.c2.t6, M.c0.t4, M.c1.t5 }
    packet P5 id 10 group 0 { M.c2.t7, M.c0.t5, M.c1.t6 }
    packet P4 id 8 group 1 { M.c2.t8, M.c0.t6, M.c1.t7 }
    packet P3 id 6 group 2 { M.c2.t9, M.c0.t7, M.c1.t8 }
    packet P2 id 4 group 3 { M.c2.t1, M.c0.t8, M.c1.t9 }
    packet P1 id 2 group 0 { M.c2.t2, M.c0.t9, M.c1.t1 }
  }
}
