dictionary constant q16_x = -500
dictionary constant q15_Y = 1.1e-14
dictionary constant q14_x = "s2"
dictionary enum q13_Y: U64 { A = 3, B = 4 } default B
dictionary struct q12_x { a: [1] U8, b: string size 5, c: F32 format "{.4f}" }
dictionary constant q11_Y = 95
dictionary constant q10_x = 6.6e-9
dictionary constant q9_Y = "s1"
dictionary enum q8_x: U8 { A = 8, B = 9 } default B
dictionary struct q7_Y { a: [2] U8, b: string size 10, c: F32 format "{.4f}" }
dictionary constant q6_x = -310
dictionary constant q5_Y = 11.11e-4
dictionary constant q4_x = "s0"
dictionary enum q3_Y: U16 { A = 13, B = 14 } default B
dictionary struct q2_x { a: [3] U8, b: string size 15, c: F32 format "{.4f}" }
dictionary constant q1_Y = 285
array T0_0 = [1] U8
struct T5_1 { m1: T0_0, a: bool }
type T10_2 = T5_1
enum T15_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
array T4_4 = [2] T15_3
struct T9_5 { m5: T4_4, a: bool }
type T14_6 = T9_5
enum T3_7 { C0 = 0, C1 = 8 }
array T8_8 = [3] T3_7
struct T13_9 { m9: T8_8, a: bool }
type T2_10 = T13_9
enum T7_11 { C0 = 0, C1 = 12, C2 = 24, C3 = 36, C4 = 48, C5 = 60 }
array T12_12 = [1] T7_11
struct T1_13 { m13: T12_12, a: bool }
type T6_14 = T1_13
enum T11_15 { C0 = 0, C1 = 16, C2 = 32, C3 = 48 }
module M {
active component C {
  include "comp_ports.inc"
  sync command K16(a: T0_0) opcode 48
  event E16(a: T0_0) severity activity high id 48 format "{}" throttle 1
  telemetry t16: T0_0 id 48
  param p16: U8 default 0 id 48 set opcode 96 save opcode 97
  product record r16: T0_0 id 48
  product container k16 id 48
  async command K15(a: T5_1) opcode 45
  event E15(a: T5_1) severity warning low id 45 format "{}"
  telemetry t15: T5_1 id 45 update on change
  param p15: U16 default 1 id 45 set opcode 94 save opcode 95
  product record r15: T5_1 array id 45
  product container k15 id 45 default priority 1
  sync command K14(a: T10_2) opcode 42
  event E14(a: T10_2) severity fatal id 42 format "{}"
  telemetry t14: T10_2 id 42
  param p14: U32 default 2 id 42 set opcode 92 save opcode 93
  product record r14: T10_2 id 42
  product container k14 id 42
  async command K13(a: T15_3) opcode 39
  event E13(a: T15_3) severity diagnostic id 39 format "{}" throttle 4
  telemetry t13: T15_3 id 39 update on change
  param p13: U64 default 3 id 39 set opcode 90 save opcode 91
  product record r13: T15_3 array id 39
  product container k13 id 39 default priority 3
  sync command K12(a: T4_4) opcode 36
  event E12(a: T4_4) severity command id 36 format "{}"
  telemetry t12: T4_4 id 36
  param p12: U8 default 4 id 36 set opcode 88 save opcode 89
  product record r12: T4_4 id 36
  product container k12 id 36
  async command K11(a: T9_5) opcode 33
  event E11(a: T9_5) severity activity high id 33 format "{}"
  telemetry t11: T9_5 id 33 update on change
  param p11: U16 default 5 id 33 set opcode 86 save opcode 87
  product record r11: T9_5 array id 33
  product container k11 id 33 default priority 5
  sync command K10(a: T14_6) opcode 30
  event E10(a: T14_6) severity warning low id 30 format "{}" throttle 7
  telemetry t10: T14_6 id 30
  param p10: U32 default 6 id 30 set opcode 84 save opcode 85
  product record r10: T14_6 id 30
  product container k10 id 30
  async command K9(a: T3_7) opcode 27
  event E9(a: T3_7) severity fatal id 27 format "{}"
  telemetry t9: T3_7 id 27 update on change
  param p9: U64 default 7 id 27 set opcode 82 save opcode 83
  product record r9: T3_7 array id 27
  product container k9 id 27 default priority 7
  sync command K8(a: T8_8) opcode 24
  event E8(a: T8_8) severity diagnostic id 24 format "{}"
  telemetry t8: T8_8 id 24
  param p8: U8 default 8 id 24 set opcode 80 save opcode 81
  product record r8: T8_8 id 24
  product container k8 id 24
  async command K7(a: T13_9) opcode 21
  event E7(a: T13_9) severity command id 21 format "{}" throttle 10
  telemetry t7: T13_9 id 21 update on change
  param p7: U16 default 9 id 21 set opcode 78 save opcode 79
  product record r7: T13_9 array id 21
  product container k7 id 21 default priority 9
  sync command K6(a: T2_10) opcode 18
  event E6(a: T2_10) severity activity high id 18 format "{}"
  telemetry t6: T2_10 id 18
  param p6: U32 default 10 id 18 set opcode 76 save opcode 77
  product record r6: T2_10 id 18
  product container k6 id 18
  async command K5(a: T7_11) opcode 15
  event E5(a: T7_11) severity warning low id 15 format "{}"
  telemetry t5: T7_11 id 15 update on change
  param p5: U64 default 11 id 15 set opcode 74 save opcode 75
  product record r5: T7_11 array id 15
  product container k5 id 15 default priority 11
  sync command K4(a: T12_12) opcode 12
  event E4(a: T12_12) severity fatal id 12 format "{}" throttle 13
  telemetry t4: T12_12 id 12
  param p4: U8 default 12 id 12 set opcode 72 save opcode 73
  product record r4: T12_12 id 12
  product container k4 id 12
  async command K3(a: T1_13) opcode 9
  event E3(a: T1_13) severity diagnostic id 9 format "{}"
  telemetry t3: T1_13 id 9 update on change
  param p3: U16 default 13 id 9 set opcode 70 save opcode 71
  product record r3: T1_13 array id 9
  product container k3 id 9 default priority 13
  sync command K2(a: T6_14) opcode 6
  event E2(a: T6_14) severity command id 6 format "{}"
  telemetry t2: T6_14 id 6
  param p2: U32 default 14 id 6 set opcode 68 save opcode 69
  product record r2: T6_14 id 6
  product container k2 id 6
  async command K1(a: T11_15) opcode 3
  event E1(a: T11_15) severity activity high id 3 format "{}" throttle 16
  telemetry t1: T11_15 id 3 update on change
  param p1: U64 default 15 id 3 set opcode 66 save opcode 67
  product record r1: T11_15 array id 3
  product container k1 id 3 default priority 15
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
    packet P16 id 32 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P15 id 30 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P14 id 28 group 2 { M.c2.t5, M.c0.t3, M.c1.t4 }
    packet P13 id 26 group 3 { M.c2.t6, M.c0.t4, M.c1.t5 }
    packet P12 id 24 group 0 { M.c2.t7, M.c0.t5, M.c1.t6 }
    packet P11 id 22 group 1 { M.c2.t8, M.c0.t6, M.c1.t7 }
    packet P10 id 20 group 2 { M.c2.t9, M.c0.t7, M.c1.t8 }
    packet P9 id 18 group 3 { M.c2.t10, M.c0.t8, M.c1.t9 }
    packet P8 id 16 group 0 { M.c2.t11, M.c0.t9, M.c1.t10 }
    packet P7 id 14 group 1 { M.c2.t12, M.c0.t10, M.c1.t11 }
    packet P6 id 12 group 2 { M.c2.t13, M.c0.t11, M.c1.t12 }
    packet P5 id 10 group 3 { M.c2.t14, M.c0.t12, M.c1.t13 }
    packet P4 id 8 group 0 { M.c2.t15, M.c0.t13, M.c1.t14 }
    packet P3 id 6 group 1 { M.c2.t16, M.c0.t14, M.c1.t15 }
    packet P2 id 4 group 2 { M.c2.t1, M.c0.t15, M.c1.t16 }
    packet P1 id 2 group 3 { M.c2.t2, M.c0.t16, M.c1.t1 }
  }
}
