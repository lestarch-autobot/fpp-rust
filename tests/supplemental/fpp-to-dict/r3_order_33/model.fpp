dictionary constant q33_x = -500
dictionary constant q32_Y = 1.1e-14
dictionary constant q31_x = "s2"
dictionary enum q30_Y: U64 { A = 3, B = 4 } default B
dictionary struct q29_x { a: [1] U8, b: string size 5, c: F32 format "{.4f}" }
dictionary constant q28_Y = 95
dictionary constant q27_x = 6.6e-9
dictionary constant q26_Y = "s1"
dictionary enum q25_x: U8 { A = 8, B = 9 } default B
dictionary struct q24_Y { a: [2] U8, b: string size 10, c: F32 format "{.4f}" }
dictionary constant q23_x = -310
dictionary constant q22_Y = 11.11e-4
dictionary constant q21_x = "s0"
dictionary enum q20_Y: U16 { A = 13, B = 14 } default B
dictionary struct q19_x { a: [3] U8, b: string size 15, c: F32 format "{.4f}" }
dictionary constant q18_Y = 285
dictionary constant q17_x = 16.16e1
dictionary constant q16_Y = "s2"
dictionary enum q15_x: U32 { A = 18, B = 19 } default B
dictionary struct q14_Y { a: [4] U8, b: string size 20, c: F32 format "{.4f}" }
dictionary constant q13_x = -120
dictionary constant q12_Y = 21.21e6
dictionary constant q11_x = "s1"
dictionary enum q10_Y: U64 { A = 23, B = 24 } default B
dictionary struct q9_x { a: [1] U8, b: string size 25, c: F32 format "{.4f}" }
dictionary constant q8_Y = 475
dictionary constant q7_x = 26.26e11
dictionary constant q6_Y = "s0"
dictionary enum q5_x: U8 { A = 28, B = 29 } default B
dictionary struct q4_Y { a: [2] U8, b: string size 30, c: F32 format "{.4f}" }
dictionary constant q3_x = 70
dictionary constant q2_Y = 31.31e-14
dictionary constant q1_x = "s2"
array T0_0 = [1] U8
struct T4_1 { m1: T0_0, a: bool }
type T8_2 = T4_1
enum T12_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
array T16_4 = [2] T12_3
struct T20_5 { m5: T16_4, a: bool }
type T24_6 = T20_5
enum T28_7 { C0 = 0, C1 = 8 }
array T32_8 = [3] T28_7
struct T3_9 { m9: T32_8, a: bool }
type T7_10 = T3_9
enum T11_11 { C0 = 0, C1 = 12, C2 = 24, C3 = 36, C4 = 48, C5 = 60 }
array T15_12 = [1] T11_11
struct T19_13 { m13: T15_12, a: bool }
type T23_14 = T19_13
enum T27_15 { C0 = 0, C1 = 16, C2 = 32, C3 = 48 }
array T31_16 = [2] T27_15
struct T2_17 { m17: T31_16, a: bool }
type T6_18 = T2_17
enum T10_19 { C0 = 0, C1 = 20 }
array T14_20 = [3] T10_19
struct T18_21 { m21: T14_20, a: bool }
type T22_22 = T18_21
enum T26_23 { C0 = 0, C1 = 24, C2 = 48, C3 = 72, C4 = 96, C5 = 120 }
array T30_24 = [1] T26_23
struct T1_25 { m25: T30_24, a: bool }
type T5_26 = T1_25
enum T9_27 { C0 = 0, C1 = 28, C2 = 56, C3 = 84 }
array T13_28 = [2] T9_27
struct T17_29 { m29: T13_28, a: bool }
type T21_30 = T17_29
enum T25_31 { C0 = 0, C1 = 32 }
array T29_32 = [3] T25_31
module M {
active component C {
  include "comp_ports.inc"
  sync command K33(a: T0_0) opcode 99
  event E33(a: T0_0) severity activity high id 99 format "{}" throttle 1
  telemetry t33: T0_0 id 99
  param p33: U8 default 0 id 99 set opcode 198 save opcode 199
  product record r33: T0_0 id 99
  product container k33 id 99
  async command K32(a: T4_1) opcode 96
  event E32(a: T4_1) severity warning low id 96 format "{}"
  telemetry t32: T4_1 id 96 update on change
  param p32: U16 default 1 id 96 set opcode 196 save opcode 197
  product record r32: T4_1 array id 96
  product container k32 id 96 default priority 1
  sync command K31(a: T8_2) opcode 93
  event E31(a: T8_2) severity fatal id 93 format "{}"
  telemetry t31: T8_2 id 93
  param p31: U32 default 2 id 93 set opcode 194 save opcode 195
  product record r31: T8_2 id 93
  product container k31 id 93
  async command K30(a: T12_3) opcode 90
  event E30(a: T12_3) severity diagnostic id 90 format "{}" throttle 4
  telemetry t30: T12_3 id 90 update on change
  param p30: U64 default 3 id 90 set opcode 192 save opcode 193
  product record r30: T12_3 array id 90
  product container k30 id 90 default priority 3
  sync command K29(a: T16_4) opcode 87
  event E29(a: T16_4) severity command id 87 format "{}"
  telemetry t29: T16_4 id 87
  param p29: U8 default 4 id 87 set opcode 190 save opcode 191
  product record r29: T16_4 id 87
  product container k29 id 87
  async command K28(a: T20_5) opcode 84
  event E28(a: T20_5) severity activity high id 84 format "{}"
  telemetry t28: T20_5 id 84 update on change
  param p28: U16 default 5 id 84 set opcode 188 save opcode 189
  product record r28: T20_5 array id 84
  product container k28 id 84 default priority 5
  sync command K27(a: T24_6) opcode 81
  event E27(a: T24_6) severity warning low id 81 format "{}" throttle 7
  telemetry t27: T24_6 id 81
  param p27: U32 default 6 id 81 set opcode 186 save opcode 187
  product record r27: T24_6 id 81
  product container k27 id 81
  async command K26(a: T28_7) opcode 78
  event E26(a: T28_7) severity fatal id 78 format "{}"
  telemetry t26: T28_7 id 78 update on change
  param p26: U64 default 7 id 78 set opcode 184 save opcode 185
  product record r26: T28_7 array id 78
  product container k26 id 78 default priority 7
  sync command K25(a: T32_8) opcode 75
  event E25(a: T32_8) severity diagnostic id 75 format "{}"
  telemetry t25: T32_8 id 75
  param p25: U8 default 8 id 75 set opcode 182 save opcode 183
  product record r25: T32_8 id 75
  product container k25 id 75
  async command K24(a: T3_9) opcode 72
  event E24(a: T3_9) severity command id 72 format "{}" throttle 10
  telemetry t24: T3_9 id 72 update on change
  param p24: U16 default 9 id 72 set opcode 180 save opcode 181
  product record r24: T3_9 array id 72
  product container k24 id 72 default priority 9
  sync command K23(a: T7_10) opcode 69
  event E23(a: T7_10) severity activity high id 69 format "{}"
  telemetry t23: T7_10 id 69
  param p23: U32 default 10 id 69 set opcode 178 save opcode 179
  product record r23: T7_10 id 69
  product container k23 id 69
  async command K22(a: T11_11) opcode 66
  event E22(a: T11_11) severity warning low id 66 format "{}"
  telemetry t22: T11_11 id 66 update on change
  param p22: U64 default 11 id 66 set opcode 176 save opcode 177
  product record r22: T11_11 array id 66
  product container k22 id 66 default priority 11
  sync command K21(a: T15_12) opcode 63
  event E21(a: T15_12) severity fatal id 63 format "{}" throttle 13
  telemetry t21: T15_12 id 63
  param p21: U8 default 12 id 63 set opcode 174 save opcode 175
  product record r21: T15_12 id 63
  product container k21 id 63
  async command K20(a: T19_13) opcode 60
  event E20(a: T19_13) severity diagnostic id 60 format "{}"
  telemetry t20: T19_13 id 60 update on change
  param p20: U16 default 13 id 60 set opcode 172 save opcode 173
  product record r20: T19_13 array id 60
  product container k20 id 60 default priority 13
  sync command K19(a: T23_14) opcode 57
  event E19(a: T23_14) severity command id 57 format "{}"
  telemetry t19: T23_14 id 57
  param p19: U32 default 14 id 57 set opcode 170 save opcode 171
  product record r19: T23_14 id 57
  product container k19 id 57
  async command K18(a: T27_15) opcode 54
  event E18(a: T27_15) severity activity high id 54 format "{}" throttle 16
  telemetry t18: T27_15 id 54 update on change
  param p18: U64 default 15 id 54 set opcode 168 save opcode 169
  product record r18: T27_15 array id 54
  product container k18 id 54 default priority 15
  sync command K17(a: T31_16) opcode 51
  event E17(a: T31_16) severity warning low id 51 format "{}"
  telemetry t17: T31_16 id 51
  param p17: U8 default 16 id 51 set opcode 166 save opcode 167
  product record r17: T31_16 id 51
  product container k17 id 51
  async command K16(a: T2_17) opcode 48
  event E16(a: T2_17) severity fatal id 48 format "{}"
  telemetry t16: T2_17 id 48 update on change
  param p16: U16 default 17 id 48 set opcode 164 save opcode 165
  product record r16: T2_17 array id 48
  product container k16 id 48 default priority 17
  sync command K15(a: T6_18) opcode 45
  event E15(a: T6_18) severity diagnostic id 45 format "{}" throttle 19
  telemetry t15: T6_18 id 45
  param p15: U32 default 18 id 45 set opcode 162 save opcode 163
  product record r15: T6_18 id 45
  product container k15 id 45
  async command K14(a: T10_19) opcode 42
  event E14(a: T10_19) severity command id 42 format "{}"
  telemetry t14: T10_19 id 42 update on change
  param p14: U64 default 19 id 42 set opcode 160 save opcode 161
  product record r14: T10_19 array id 42
  product container k14 id 42 default priority 19
  sync command K13(a: T14_20) opcode 39
  event E13(a: T14_20) severity activity high id 39 format "{}"
  telemetry t13: T14_20 id 39
  param p13: U8 default 20 id 39 set opcode 158 save opcode 159
  product record r13: T14_20 id 39
  product container k13 id 39
  async command K12(a: T18_21) opcode 36
  event E12(a: T18_21) severity warning low id 36 format "{}" throttle 22
  telemetry t12: T18_21 id 36 update on change
  param p12: U16 default 21 id 36 set opcode 156 save opcode 157
  product record r12: T18_21 array id 36
  product container k12 id 36 default priority 21
  sync command K11(a: T22_22) opcode 33
  event E11(a: T22_22) severity fatal id 33 format "{}"
  telemetry t11: T22_22 id 33
  param p11: U32 default 22 id 33 set opcode 154 save opcode 155
  product record r11: T22_22 id 33
  product container k11 id 33
  async command K10(a: T26_23) opcode 30
  event E10(a: T26_23) severity diagnostic id 30 format "{}"
  telemetry t10: T26_23 id 30 update on change
  param p10: U64 default 23 id 30 set opcode 152 save opcode 153
  product record r10: T26_23 array id 30
  product container k10 id 30 default priority 23
  sync command K9(a: T30_24) opcode 27
  event E9(a: T30_24) severity command id 27 format "{}" throttle 25
  telemetry t9: T30_24 id 27
  param p9: U8 default 24 id 27 set opcode 150 save opcode 151
  product record r9: T30_24 id 27
  product container k9 id 27
  async command K8(a: T1_25) opcode 24
  event E8(a: T1_25) severity activity high id 24 format "{}"
  telemetry t8: T1_25 id 24 update on change
  param p8: U16 default 25 id 24 set opcode 148 save opcode 149
  product record r8: T1_25 array id 24
  product container k8 id 24 default priority 25
  sync command K7(a: T5_26) opcode 21
  event E7(a: T5_26) severity warning low id 21 format "{}"
  telemetry t7: T5_26 id 21
  param p7: U32 default 26 id 21 set opcode 146 save opcode 147
  product record r7: T5_26 id 21
  product container k7 id 21
  async command K6(a: T9_27) opcode 18
  event E6(a: T9_27) severity fatal id 18 format "{}" throttle 28
  telemetry t6: T9_27 id 18 update on change
  param p6: U64 default 27 id 18 set opcode 144 save opcode 145
  product record r6: T9_27 array id 18
  product container k6 id 18 default priority 27
  sync command K5(a: T13_28) opcode 15
  event E5(a: T13_28) severity diagnostic id 15 format "{}"
  telemetry t5: T13_28 id 15
  param p5: U8 default 28 id 15 set opcode 142 save opcode 143
  product record r5: T13_28 id 15
  product container k5 id 15
  async command K4(a: T17_29) opcode 12
  event E4(a: T17_29) severity command id 12 format "{}"
  telemetry t4: T17_29 id 12 update on change
  param p4: U16 default 29 id 12 set opcode 140 save opcode 141
  product record r4: T17_29 array id 12
  product container k4 id 12 default priority 29
  sync command K3(a: T21_30) opcode 9
  event E3(a: T21_30) severity activity high id 9 format "{}" throttle 31
  telemetry t3: T21_30 id 9
  param p3: U32 default 30 id 9 set opcode 138 save opcode 139
  product record r3: T21_30 id 9
  product container k3 id 9
  async command K2(a: T25_31) opcode 6
  event E2(a: T25_31) severity warning low id 6 format "{}"
  telemetry t2: T25_31 id 6 update on change
  param p2: U64 default 31 id 6 set opcode 136 save opcode 137
  product record r2: T25_31 array id 6
  product container k2 id 6 default priority 31
  sync command K1(a: T29_32) opcode 3
  event E1(a: T29_32) severity fatal id 3 format "{}"
  telemetry t1: T29_32 id 3
  param p1: U8 default 32 id 3 set opcode 134 save opcode 135
  product record r1: T29_32 id 3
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
    packet P33 id 66 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P32 id 64 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P31 id 62 group 2 { M.c2.t5, M.c0.t3, M.c1.t4 }
    packet P30 id 60 group 3 { M.c2.t6, M.c0.t4, M.c1.t5 }
    packet P29 id 58 group 0 { M.c2.t7, M.c0.t5, M.c1.t6 }
    packet P28 id 56 group 1 { M.c2.t8, M.c0.t6, M.c1.t7 }
    packet P27 id 54 group 2 { M.c2.t9, M.c0.t7, M.c1.t8 }
    packet P26 id 52 group 3 { M.c2.t10, M.c0.t8, M.c1.t9 }
    packet P25 id 50 group 0 { M.c2.t11, M.c0.t9, M.c1.t10 }
    packet P24 id 48 group 1 { M.c2.t12, M.c0.t10, M.c1.t11 }
    packet P23 id 46 group 2 { M.c2.t13, M.c0.t11, M.c1.t12 }
    packet P22 id 44 group 3 { M.c2.t14, M.c0.t12, M.c1.t13 }
    packet P21 id 42 group 0 { M.c2.t15, M.c0.t13, M.c1.t14 }
    packet P20 id 40 group 1 { M.c2.t16, M.c0.t14, M.c1.t15 }
    packet P19 id 38 group 2 { M.c2.t17, M.c0.t15, M.c1.t16 }
    packet P18 id 36 group 3 { M.c2.t18, M.c0.t16, M.c1.t17 }
    packet P17 id 34 group 0 { M.c2.t19, M.c0.t17, M.c1.t18 }
    packet P16 id 32 group 1 { M.c2.t20, M.c0.t18, M.c1.t19 }
    packet P15 id 30 group 2 { M.c2.t21, M.c0.t19, M.c1.t20 }
    packet P14 id 28 group 3 { M.c2.t22, M.c0.t20, M.c1.t21 }
    packet P13 id 26 group 0 { M.c2.t23, M.c0.t21, M.c1.t22 }
    packet P12 id 24 group 1 { M.c2.t24, M.c0.t22, M.c1.t23 }
    packet P11 id 22 group 2 { M.c2.t25, M.c0.t23, M.c1.t24 }
    packet P10 id 20 group 3 { M.c2.t26, M.c0.t24, M.c1.t25 }
    packet P9 id 18 group 0 { M.c2.t27, M.c0.t25, M.c1.t26 }
    packet P8 id 16 group 1 { M.c2.t28, M.c0.t26, M.c1.t27 }
    packet P7 id 14 group 2 { M.c2.t29, M.c0.t27, M.c1.t28 }
    packet P6 id 12 group 3 { M.c2.t30, M.c0.t28, M.c1.t29 }
    packet P5 id 10 group 0 { M.c2.t31, M.c0.t29, M.c1.t30 }
    packet P4 id 8 group 1 { M.c2.t32, M.c0.t30, M.c1.t31 }
    packet P3 id 6 group 2 { M.c2.t33, M.c0.t31, M.c1.t32 }
    packet P2 id 4 group 3 { M.c2.t1, M.c0.t32, M.c1.t33 }
    packet P1 id 2 group 0 { M.c2.t2, M.c0.t33, M.c1.t1 }
  }
}
