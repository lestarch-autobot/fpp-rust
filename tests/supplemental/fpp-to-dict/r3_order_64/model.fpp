dictionary constant q64_x = -500
dictionary constant q63_Y = 1.1e-14
dictionary constant q62_x = "s2"
dictionary enum q61_Y: U64 { A = 3, B = 4 } default B
dictionary struct q60_x { a: [1] U8, b: string size 5, c: F32 format "{.4f}" }
dictionary constant q59_Y = 95
dictionary constant q58_x = 6.6e-9
dictionary constant q57_Y = "s1"
dictionary enum q56_x: U8 { A = 8, B = 9 } default B
dictionary struct q55_Y { a: [2] U8, b: string size 10, c: F32 format "{.4f}" }
dictionary constant q54_x = -310
dictionary constant q53_Y = 11.11e-4
dictionary constant q52_x = "s0"
dictionary enum q51_Y: U16 { A = 13, B = 14 } default B
dictionary struct q50_x { a: [3] U8, b: string size 15, c: F32 format "{.4f}" }
dictionary constant q49_Y = 285
dictionary constant q48_x = 16.16e1
dictionary constant q47_Y = "s2"
dictionary enum q46_x: U32 { A = 18, B = 19 } default B
dictionary struct q45_Y { a: [4] U8, b: string size 20, c: F32 format "{.4f}" }
dictionary constant q44_x = -120
dictionary constant q43_Y = 21.21e6
dictionary constant q42_x = "s1"
dictionary enum q41_Y: U64 { A = 23, B = 24 } default B
dictionary struct q40_x { a: [1] U8, b: string size 25, c: F32 format "{.4f}" }
dictionary constant q39_Y = 475
dictionary constant q38_x = 26.26e11
dictionary constant q37_Y = "s0"
dictionary enum q36_x: U8 { A = 28, B = 29 } default B
dictionary struct q35_Y { a: [2] U8, b: string size 30, c: F32 format "{.4f}" }
dictionary constant q34_x = 70
dictionary constant q33_Y = 31.31e-14
dictionary constant q32_x = "s2"
dictionary enum q31_Y: U16 { A = 33, B = 34 } default B
dictionary struct q30_x { a: [3] U8, b: string size 35, c: F32 format "{.4f}" }
dictionary constant q29_Y = -335
dictionary constant q28_x = 36.36e-9
dictionary constant q27_Y = "s1"
dictionary enum q26_x: U32 { A = 38, B = 39 } default B
dictionary struct q25_Y { a: [4] U8, b: string size 40, c: F32 format "{.4f}" }
dictionary constant q24_x = 260
dictionary constant q23_Y = 41.41e-4
dictionary constant q22_x = "s0"
dictionary enum q21_Y: U64 { A = 43, B = 44 } default B
dictionary struct q20_x { a: [1] U8, b: string size 45, c: F32 format "{.4f}" }
dictionary constant q19_Y = -145
dictionary constant q18_x = 46.46e1
dictionary constant q17_Y = "s2"
dictionary enum q16_x: U8 { A = 48, B = 49 } default B
dictionary struct q15_Y { a: [2] U8, b: string size 50, c: F32 format "{.4f}" }
dictionary constant q14_x = 450
dictionary constant q13_Y = 51.51e6
dictionary constant q12_x = "s1"
dictionary enum q11_Y: U16 { A = 53, B = 54 } default B
dictionary struct q10_x { a: [3] U8, b: string size 55, c: F32 format "{.4f}" }
dictionary constant q9_Y = 45
dictionary constant q8_x = 56.56e11
dictionary constant q7_Y = "s0"
dictionary enum q6_x: U32 { A = 58, B = 59 } default B
dictionary struct q5_Y { a: [4] U8, b: string size 60, c: F32 format "{.4f}" }
dictionary constant q4_x = -360
dictionary constant q3_Y = 61.61e-14
dictionary constant q2_x = "s2"
dictionary enum q1_Y: U64 { A = 63, B = 64 } default B
array T0_0 = [1] U8
struct T37_1 { m1: T0_0, a: bool }
type T10_2 = T37_1
enum T47_3 { C0 = 0, C1 = 4, C2 = 8, C3 = 12 }
array T20_4 = [2] T47_3
struct T57_5 { m5: T20_4, a: bool }
type T30_6 = T57_5
enum T3_7 { C0 = 0, C1 = 8 }
array T40_8 = [3] T3_7
struct T13_9 { m9: T40_8, a: bool }
type T50_10 = T13_9
enum T23_11 { C0 = 0, C1 = 12, C2 = 24, C3 = 36, C4 = 48, C5 = 60 }
array T60_12 = [1] T23_11
struct T33_13 { m13: T60_12, a: bool }
type T6_14 = T33_13
enum T43_15 { C0 = 0, C1 = 16, C2 = 32, C3 = 48 }
array T16_16 = [2] T43_15
struct T53_17 { m17: T16_16, a: bool }
type T26_18 = T53_17
enum T63_19 { C0 = 0, C1 = 20 }
array T36_20 = [3] T63_19
struct T9_21 { m21: T36_20, a: bool }
type T46_22 = T9_21
enum T19_23 { C0 = 0, C1 = 24, C2 = 48, C3 = 72, C4 = 96, C5 = 120 }
array T56_24 = [1] T19_23
struct T29_25 { m25: T56_24, a: bool }
type T2_26 = T29_25
enum T39_27 { C0 = 0, C1 = 28, C2 = 56, C3 = 84 }
array T12_28 = [2] T39_27
struct T49_29 { m29: T12_28, a: bool }
type T22_30 = T49_29
enum T59_31 { C0 = 0, C1 = 32 }
array T32_32 = [3] T59_31
struct T5_33 { m33: T32_32, a: bool }
type T42_34 = T5_33
enum T15_35 { C0 = 0, C1 = 36, C2 = 72, C3 = 108, C4 = 144, C5 = 180 }
array T52_36 = [1] T15_35
struct T25_37 { m37: T52_36, a: bool }
type T62_38 = T25_37
enum T35_39 { C0 = 0, C1 = 40, C2 = 80, C3 = 120 }
array T8_40 = [2] T35_39
struct T45_41 { m41: T8_40, a: bool }
type T18_42 = T45_41
enum T55_43 { C0 = 0, C1 = 44 }
array T28_44 = [3] T55_43
struct T1_45 { m45: T28_44, a: bool }
type T38_46 = T1_45
enum T11_47 { C0 = 0, C1 = 48, C2 = 96, C3 = 144, C4 = 192, C5 = 240 }
array T48_48 = [1] T11_47
struct T21_49 { m49: T48_48, a: bool }
type T58_50 = T21_49
enum T31_51 { C0 = 0, C1 = 52, C2 = 104, C3 = 156 }
array T4_52 = [2] T31_51
struct T41_53 { m53: T4_52, a: bool }
type T14_54 = T41_53
enum T51_55 { C0 = 0, C1 = 56 }
array T24_56 = [3] T51_55
struct T61_57 { m57: T24_56, a: bool }
type T34_58 = T61_57
enum T7_59 { C0 = 0, C1 = 60, C2 = 120, C3 = 180, C4 = 240, C5 = 300 }
array T44_60 = [1] T7_59
struct T17_61 { m61: T44_60, a: bool }
type T54_62 = T17_61
enum T27_63 { C0 = 0, C1 = 64, C2 = 128, C3 = 192 }
module M {
active component C {
  include "comp_ports.inc"
  sync command K64(a: T0_0) opcode 192
  event E64(a: T0_0) severity activity high id 192 format "{}" throttle 1
  telemetry t64: T0_0 id 192
  param p64: U8 default 0 id 192 set opcode 384 save opcode 385
  product record r64: T0_0 id 192
  product container k64 id 192
  async command K63(a: T37_1) opcode 189
  event E63(a: T37_1) severity warning low id 189 format "{}"
  telemetry t63: T37_1 id 189 update on change
  param p63: U16 default 1 id 189 set opcode 382 save opcode 383
  product record r63: T37_1 array id 189
  product container k63 id 189 default priority 1
  sync command K62(a: T10_2) opcode 186
  event E62(a: T10_2) severity fatal id 186 format "{}"
  telemetry t62: T10_2 id 186
  param p62: U32 default 2 id 186 set opcode 380 save opcode 381
  product record r62: T10_2 id 186
  product container k62 id 186
  async command K61(a: T47_3) opcode 183
  event E61(a: T47_3) severity diagnostic id 183 format "{}" throttle 4
  telemetry t61: T47_3 id 183 update on change
  param p61: U64 default 3 id 183 set opcode 378 save opcode 379
  product record r61: T47_3 array id 183
  product container k61 id 183 default priority 3
  sync command K60(a: T20_4) opcode 180
  event E60(a: T20_4) severity command id 180 format "{}"
  telemetry t60: T20_4 id 180
  param p60: U8 default 4 id 180 set opcode 376 save opcode 377
  product record r60: T20_4 id 180
  product container k60 id 180
  async command K59(a: T57_5) opcode 177
  event E59(a: T57_5) severity activity high id 177 format "{}"
  telemetry t59: T57_5 id 177 update on change
  param p59: U16 default 5 id 177 set opcode 374 save opcode 375
  product record r59: T57_5 array id 177
  product container k59 id 177 default priority 5
  sync command K58(a: T30_6) opcode 174
  event E58(a: T30_6) severity warning low id 174 format "{}" throttle 7
  telemetry t58: T30_6 id 174
  param p58: U32 default 6 id 174 set opcode 372 save opcode 373
  product record r58: T30_6 id 174
  product container k58 id 174
  async command K57(a: T3_7) opcode 171
  event E57(a: T3_7) severity fatal id 171 format "{}"
  telemetry t57: T3_7 id 171 update on change
  param p57: U64 default 7 id 171 set opcode 370 save opcode 371
  product record r57: T3_7 array id 171
  product container k57 id 171 default priority 7
  sync command K56(a: T40_8) opcode 168
  event E56(a: T40_8) severity diagnostic id 168 format "{}"
  telemetry t56: T40_8 id 168
  param p56: U8 default 8 id 168 set opcode 368 save opcode 369
  product record r56: T40_8 id 168
  product container k56 id 168
  async command K55(a: T13_9) opcode 165
  event E55(a: T13_9) severity command id 165 format "{}" throttle 10
  telemetry t55: T13_9 id 165 update on change
  param p55: U16 default 9 id 165 set opcode 366 save opcode 367
  product record r55: T13_9 array id 165
  product container k55 id 165 default priority 9
  sync command K54(a: T50_10) opcode 162
  event E54(a: T50_10) severity activity high id 162 format "{}"
  telemetry t54: T50_10 id 162
  param p54: U32 default 10 id 162 set opcode 364 save opcode 365
  product record r54: T50_10 id 162
  product container k54 id 162
  async command K53(a: T23_11) opcode 159
  event E53(a: T23_11) severity warning low id 159 format "{}"
  telemetry t53: T23_11 id 159 update on change
  param p53: U64 default 11 id 159 set opcode 362 save opcode 363
  product record r53: T23_11 array id 159
  product container k53 id 159 default priority 11
  sync command K52(a: T60_12) opcode 156
  event E52(a: T60_12) severity fatal id 156 format "{}" throttle 13
  telemetry t52: T60_12 id 156
  param p52: U8 default 12 id 156 set opcode 360 save opcode 361
  product record r52: T60_12 id 156
  product container k52 id 156
  async command K51(a: T33_13) opcode 153
  event E51(a: T33_13) severity diagnostic id 153 format "{}"
  telemetry t51: T33_13 id 153 update on change
  param p51: U16 default 13 id 153 set opcode 358 save opcode 359
  product record r51: T33_13 array id 153
  product container k51 id 153 default priority 13
  sync command K50(a: T6_14) opcode 150
  event E50(a: T6_14) severity command id 150 format "{}"
  telemetry t50: T6_14 id 150
  param p50: U32 default 14 id 150 set opcode 356 save opcode 357
  product record r50: T6_14 id 150
  product container k50 id 150
  async command K49(a: T43_15) opcode 147
  event E49(a: T43_15) severity activity high id 147 format "{}" throttle 16
  telemetry t49: T43_15 id 147 update on change
  param p49: U64 default 15 id 147 set opcode 354 save opcode 355
  product record r49: T43_15 array id 147
  product container k49 id 147 default priority 15
  sync command K48(a: T16_16) opcode 144
  event E48(a: T16_16) severity warning low id 144 format "{}"
  telemetry t48: T16_16 id 144
  param p48: U8 default 16 id 144 set opcode 352 save opcode 353
  product record r48: T16_16 id 144
  product container k48 id 144
  async command K47(a: T53_17) opcode 141
  event E47(a: T53_17) severity fatal id 141 format "{}"
  telemetry t47: T53_17 id 141 update on change
  param p47: U16 default 17 id 141 set opcode 350 save opcode 351
  product record r47: T53_17 array id 141
  product container k47 id 141 default priority 17
  sync command K46(a: T26_18) opcode 138
  event E46(a: T26_18) severity diagnostic id 138 format "{}" throttle 19
  telemetry t46: T26_18 id 138
  param p46: U32 default 18 id 138 set opcode 348 save opcode 349
  product record r46: T26_18 id 138
  product container k46 id 138
  async command K45(a: T63_19) opcode 135
  event E45(a: T63_19) severity command id 135 format "{}"
  telemetry t45: T63_19 id 135 update on change
  param p45: U64 default 19 id 135 set opcode 346 save opcode 347
  product record r45: T63_19 array id 135
  product container k45 id 135 default priority 19
  sync command K44(a: T36_20) opcode 132
  event E44(a: T36_20) severity activity high id 132 format "{}"
  telemetry t44: T36_20 id 132
  param p44: U8 default 20 id 132 set opcode 344 save opcode 345
  product record r44: T36_20 id 132
  product container k44 id 132
  async command K43(a: T9_21) opcode 129
  event E43(a: T9_21) severity warning low id 129 format "{}" throttle 22
  telemetry t43: T9_21 id 129 update on change
  param p43: U16 default 21 id 129 set opcode 342 save opcode 343
  product record r43: T9_21 array id 129
  product container k43 id 129 default priority 21
  sync command K42(a: T46_22) opcode 126
  event E42(a: T46_22) severity fatal id 126 format "{}"
  telemetry t42: T46_22 id 126
  param p42: U32 default 22 id 126 set opcode 340 save opcode 341
  product record r42: T46_22 id 126
  product container k42 id 126
  async command K41(a: T19_23) opcode 123
  event E41(a: T19_23) severity diagnostic id 123 format "{}"
  telemetry t41: T19_23 id 123 update on change
  param p41: U64 default 23 id 123 set opcode 338 save opcode 339
  product record r41: T19_23 array id 123
  product container k41 id 123 default priority 23
  sync command K40(a: T56_24) opcode 120
  event E40(a: T56_24) severity command id 120 format "{}" throttle 25
  telemetry t40: T56_24 id 120
  param p40: U8 default 24 id 120 set opcode 336 save opcode 337
  product record r40: T56_24 id 120
  product container k40 id 120
  async command K39(a: T29_25) opcode 117
  event E39(a: T29_25) severity activity high id 117 format "{}"
  telemetry t39: T29_25 id 117 update on change
  param p39: U16 default 25 id 117 set opcode 334 save opcode 335
  product record r39: T29_25 array id 117
  product container k39 id 117 default priority 25
  sync command K38(a: T2_26) opcode 114
  event E38(a: T2_26) severity warning low id 114 format "{}"
  telemetry t38: T2_26 id 114
  param p38: U32 default 26 id 114 set opcode 332 save opcode 333
  product record r38: T2_26 id 114
  product container k38 id 114
  async command K37(a: T39_27) opcode 111
  event E37(a: T39_27) severity fatal id 111 format "{}" throttle 28
  telemetry t37: T39_27 id 111 update on change
  param p37: U64 default 27 id 111 set opcode 330 save opcode 331
  product record r37: T39_27 array id 111
  product container k37 id 111 default priority 27
  sync command K36(a: T12_28) opcode 108
  event E36(a: T12_28) severity diagnostic id 108 format "{}"
  telemetry t36: T12_28 id 108
  param p36: U8 default 28 id 108 set opcode 328 save opcode 329
  product record r36: T12_28 id 108
  product container k36 id 108
  async command K35(a: T49_29) opcode 105
  event E35(a: T49_29) severity command id 105 format "{}"
  telemetry t35: T49_29 id 105 update on change
  param p35: U16 default 29 id 105 set opcode 326 save opcode 327
  product record r35: T49_29 array id 105
  product container k35 id 105 default priority 29
  sync command K34(a: T22_30) opcode 102
  event E34(a: T22_30) severity activity high id 102 format "{}" throttle 31
  telemetry t34: T22_30 id 102
  param p34: U32 default 30 id 102 set opcode 324 save opcode 325
  product record r34: T22_30 id 102
  product container k34 id 102
  async command K33(a: T59_31) opcode 99
  event E33(a: T59_31) severity warning low id 99 format "{}"
  telemetry t33: T59_31 id 99 update on change
  param p33: U64 default 31 id 99 set opcode 322 save opcode 323
  product record r33: T59_31 array id 99
  product container k33 id 99 default priority 31
  sync command K32(a: T32_32) opcode 96
  event E32(a: T32_32) severity fatal id 96 format "{}"
  telemetry t32: T32_32 id 96
  param p32: U8 default 32 id 96 set opcode 320 save opcode 321
  product record r32: T32_32 id 96
  product container k32 id 96
  async command K31(a: T5_33) opcode 93
  event E31(a: T5_33) severity diagnostic id 93 format "{}" throttle 34
  telemetry t31: T5_33 id 93 update on change
  param p31: U16 default 33 id 93 set opcode 318 save opcode 319
  product record r31: T5_33 array id 93
  product container k31 id 93 default priority 33
  sync command K30(a: T42_34) opcode 90
  event E30(a: T42_34) severity command id 90 format "{}"
  telemetry t30: T42_34 id 90
  param p30: U32 default 34 id 90 set opcode 316 save opcode 317
  product record r30: T42_34 id 90
  product container k30 id 90
  async command K29(a: T15_35) opcode 87
  event E29(a: T15_35) severity activity high id 87 format "{}"
  telemetry t29: T15_35 id 87 update on change
  param p29: U64 default 35 id 87 set opcode 314 save opcode 315
  product record r29: T15_35 array id 87
  product container k29 id 87 default priority 35
  sync command K28(a: T52_36) opcode 84
  event E28(a: T52_36) severity warning low id 84 format "{}" throttle 37
  telemetry t28: T52_36 id 84
  param p28: U8 default 36 id 84 set opcode 312 save opcode 313
  product record r28: T52_36 id 84
  product container k28 id 84
  async command K27(a: T25_37) opcode 81
  event E27(a: T25_37) severity fatal id 81 format "{}"
  telemetry t27: T25_37 id 81 update on change
  param p27: U16 default 37 id 81 set opcode 310 save opcode 311
  product record r27: T25_37 array id 81
  product container k27 id 81 default priority 37
  sync command K26(a: T62_38) opcode 78
  event E26(a: T62_38) severity diagnostic id 78 format "{}"
  telemetry t26: T62_38 id 78
  param p26: U32 default 38 id 78 set opcode 308 save opcode 309
  product record r26: T62_38 id 78
  product container k26 id 78
  async command K25(a: T35_39) opcode 75
  event E25(a: T35_39) severity command id 75 format "{}" throttle 40
  telemetry t25: T35_39 id 75 update on change
  param p25: U64 default 39 id 75 set opcode 306 save opcode 307
  product record r25: T35_39 array id 75
  product container k25 id 75 default priority 39
  sync command K24(a: T8_40) opcode 72
  event E24(a: T8_40) severity activity high id 72 format "{}"
  telemetry t24: T8_40 id 72
  param p24: U8 default 40 id 72 set opcode 304 save opcode 305
  product record r24: T8_40 id 72
  product container k24 id 72
  async command K23(a: T45_41) opcode 69
  event E23(a: T45_41) severity warning low id 69 format "{}"
  telemetry t23: T45_41 id 69 update on change
  param p23: U16 default 41 id 69 set opcode 302 save opcode 303
  product record r23: T45_41 array id 69
  product container k23 id 69 default priority 41
  sync command K22(a: T18_42) opcode 66
  event E22(a: T18_42) severity fatal id 66 format "{}" throttle 43
  telemetry t22: T18_42 id 66
  param p22: U32 default 42 id 66 set opcode 300 save opcode 301
  product record r22: T18_42 id 66
  product container k22 id 66
  async command K21(a: T55_43) opcode 63
  event E21(a: T55_43) severity diagnostic id 63 format "{}"
  telemetry t21: T55_43 id 63 update on change
  param p21: U64 default 43 id 63 set opcode 298 save opcode 299
  product record r21: T55_43 array id 63
  product container k21 id 63 default priority 43
  sync command K20(a: T28_44) opcode 60
  event E20(a: T28_44) severity command id 60 format "{}"
  telemetry t20: T28_44 id 60
  param p20: U8 default 44 id 60 set opcode 296 save opcode 297
  product record r20: T28_44 id 60
  product container k20 id 60
  async command K19(a: T1_45) opcode 57
  event E19(a: T1_45) severity activity high id 57 format "{}" throttle 46
  telemetry t19: T1_45 id 57 update on change
  param p19: U16 default 45 id 57 set opcode 294 save opcode 295
  product record r19: T1_45 array id 57
  product container k19 id 57 default priority 45
  sync command K18(a: T38_46) opcode 54
  event E18(a: T38_46) severity warning low id 54 format "{}"
  telemetry t18: T38_46 id 54
  param p18: U32 default 46 id 54 set opcode 292 save opcode 293
  product record r18: T38_46 id 54
  product container k18 id 54
  async command K17(a: T11_47) opcode 51
  event E17(a: T11_47) severity fatal id 51 format "{}"
  telemetry t17: T11_47 id 51 update on change
  param p17: U64 default 47 id 51 set opcode 290 save opcode 291
  product record r17: T11_47 array id 51
  product container k17 id 51 default priority 47
  sync command K16(a: T48_48) opcode 48
  event E16(a: T48_48) severity diagnostic id 48 format "{}" throttle 49
  telemetry t16: T48_48 id 48
  param p16: U8 default 48 id 48 set opcode 288 save opcode 289
  product record r16: T48_48 id 48
  product container k16 id 48
  async command K15(a: T21_49) opcode 45
  event E15(a: T21_49) severity command id 45 format "{}"
  telemetry t15: T21_49 id 45 update on change
  param p15: U16 default 49 id 45 set opcode 286 save opcode 287
  product record r15: T21_49 array id 45
  product container k15 id 45 default priority 49
  sync command K14(a: T58_50) opcode 42
  event E14(a: T58_50) severity activity high id 42 format "{}"
  telemetry t14: T58_50 id 42
  param p14: U32 default 50 id 42 set opcode 284 save opcode 285
  product record r14: T58_50 id 42
  product container k14 id 42
  async command K13(a: T31_51) opcode 39
  event E13(a: T31_51) severity warning low id 39 format "{}" throttle 52
  telemetry t13: T31_51 id 39 update on change
  param p13: U64 default 51 id 39 set opcode 282 save opcode 283
  product record r13: T31_51 array id 39
  product container k13 id 39 default priority 51
  sync command K12(a: T4_52) opcode 36
  event E12(a: T4_52) severity fatal id 36 format "{}"
  telemetry t12: T4_52 id 36
  param p12: U8 default 52 id 36 set opcode 280 save opcode 281
  product record r12: T4_52 id 36
  product container k12 id 36
  async command K11(a: T41_53) opcode 33
  event E11(a: T41_53) severity diagnostic id 33 format "{}"
  telemetry t11: T41_53 id 33 update on change
  param p11: U16 default 53 id 33 set opcode 278 save opcode 279
  product record r11: T41_53 array id 33
  product container k11 id 33 default priority 53
  sync command K10(a: T14_54) opcode 30
  event E10(a: T14_54) severity command id 30 format "{}" throttle 55
  telemetry t10: T14_54 id 30
  param p10: U32 default 54 id 30 set opcode 276 save opcode 277
  product record r10: T14_54 id 30
  product container k10 id 30
  async command K9(a: T51_55) opcode 27
  event E9(a: T51_55) severity activity high id 27 format "{}"
  telemetry t9: T51_55 id 27 update on change
  param p9: U64 default 55 id 27 set opcode 274 save opcode 275
  product record r9: T51_55 array id 27
  product container k9 id 27 default priority 55
  sync command K8(a: T24_56) opcode 24
  event E8(a: T24_56) severity warning low id 24 format "{}"
  telemetry t8: T24_56 id 24
  param p8: U8 default 56 id 24 set opcode 272 save opcode 273
  product record r8: T24_56 id 24
  product container k8 id 24
  async command K7(a: T61_57) opcode 21
  event E7(a: T61_57) severity fatal id 21 format "{}" throttle 58
  telemetry t7: T61_57 id 21 update on change
  param p7: U16 default 57 id 21 set opcode 270 save opcode 271
  product record r7: T61_57 array id 21
  product container k7 id 21 default priority 57
  sync command K6(a: T34_58) opcode 18
  event E6(a: T34_58) severity diagnostic id 18 format "{}"
  telemetry t6: T34_58 id 18
  param p6: U32 default 58 id 18 set opcode 268 save opcode 269
  product record r6: T34_58 id 18
  product container k6 id 18
  async command K5(a: T7_59) opcode 15
  event E5(a: T7_59) severity command id 15 format "{}"
  telemetry t5: T7_59 id 15 update on change
  param p5: U64 default 59 id 15 set opcode 266 save opcode 267
  product record r5: T7_59 array id 15
  product container k5 id 15 default priority 59
  sync command K4(a: T44_60) opcode 12
  event E4(a: T44_60) severity activity high id 12 format "{}" throttle 61
  telemetry t4: T44_60 id 12
  param p4: U8 default 60 id 12 set opcode 264 save opcode 265
  product record r4: T44_60 id 12
  product container k4 id 12
  async command K3(a: T17_61) opcode 9
  event E3(a: T17_61) severity warning low id 9 format "{}"
  telemetry t3: T17_61 id 9 update on change
  param p3: U16 default 61 id 9 set opcode 262 save opcode 263
  product record r3: T17_61 array id 9
  product container k3 id 9 default priority 61
  sync command K2(a: T54_62) opcode 6
  event E2(a: T54_62) severity fatal id 6 format "{}"
  telemetry t2: T54_62 id 6
  param p2: U32 default 62 id 6 set opcode 260 save opcode 261
  product record r2: T54_62 id 6
  product container k2 id 6
  async command K1(a: T27_63) opcode 3
  event E1(a: T27_63) severity diagnostic id 3 format "{}" throttle 64
  telemetry t1: T27_63 id 3 update on change
  param p1: U64 default 63 id 3 set opcode 258 save opcode 259
  product record r1: T27_63 array id 3
  product container k1 id 3 default priority 63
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
    packet P64 id 128 group 0 { M.c2.t3, M.c0.t1, M.c1.t2 }
    packet P63 id 126 group 1 { M.c2.t4, M.c0.t2, M.c1.t3 }
    packet P62 id 124 group 2 { M.c2.t5, M.c0.t3, M.c1.t4 }
    packet P61 id 122 group 3 { M.c2.t6, M.c0.t4, M.c1.t5 }
    packet P60 id 120 group 0 { M.c2.t7, M.c0.t5, M.c1.t6 }
    packet P59 id 118 group 1 { M.c2.t8, M.c0.t6, M.c1.t7 }
    packet P58 id 116 group 2 { M.c2.t9, M.c0.t7, M.c1.t8 }
    packet P57 id 114 group 3 { M.c2.t10, M.c0.t8, M.c1.t9 }
    packet P56 id 112 group 0 { M.c2.t11, M.c0.t9, M.c1.t10 }
    packet P55 id 110 group 1 { M.c2.t12, M.c0.t10, M.c1.t11 }
    packet P54 id 108 group 2 { M.c2.t13, M.c0.t11, M.c1.t12 }
    packet P53 id 106 group 3 { M.c2.t14, M.c0.t12, M.c1.t13 }
    packet P52 id 104 group 0 { M.c2.t15, M.c0.t13, M.c1.t14 }
    packet P51 id 102 group 1 { M.c2.t16, M.c0.t14, M.c1.t15 }
    packet P50 id 100 group 2 { M.c2.t17, M.c0.t15, M.c1.t16 }
    packet P49 id 98 group 3 { M.c2.t18, M.c0.t16, M.c1.t17 }
    packet P48 id 96 group 0 { M.c2.t19, M.c0.t17, M.c1.t18 }
    packet P47 id 94 group 1 { M.c2.t20, M.c0.t18, M.c1.t19 }
    packet P46 id 92 group 2 { M.c2.t21, M.c0.t19, M.c1.t20 }
    packet P45 id 90 group 3 { M.c2.t22, M.c0.t20, M.c1.t21 }
    packet P44 id 88 group 0 { M.c2.t23, M.c0.t21, M.c1.t22 }
    packet P43 id 86 group 1 { M.c2.t24, M.c0.t22, M.c1.t23 }
    packet P42 id 84 group 2 { M.c2.t25, M.c0.t23, M.c1.t24 }
    packet P41 id 82 group 3 { M.c2.t26, M.c0.t24, M.c1.t25 }
    packet P40 id 80 group 0 { M.c2.t27, M.c0.t25, M.c1.t26 }
    packet P39 id 78 group 1 { M.c2.t28, M.c0.t26, M.c1.t27 }
    packet P38 id 76 group 2 { M.c2.t29, M.c0.t27, M.c1.t28 }
    packet P37 id 74 group 3 { M.c2.t30, M.c0.t28, M.c1.t29 }
    packet P36 id 72 group 0 { M.c2.t31, M.c0.t29, M.c1.t30 }
    packet P35 id 70 group 1 { M.c2.t32, M.c0.t30, M.c1.t31 }
    packet P34 id 68 group 2 { M.c2.t33, M.c0.t31, M.c1.t32 }
    packet P33 id 66 group 3 { M.c2.t34, M.c0.t32, M.c1.t33 }
    packet P32 id 64 group 0 { M.c2.t35, M.c0.t33, M.c1.t34 }
    packet P31 id 62 group 1 { M.c2.t36, M.c0.t34, M.c1.t35 }
    packet P30 id 60 group 2 { M.c2.t37, M.c0.t35, M.c1.t36 }
    packet P29 id 58 group 3 { M.c2.t38, M.c0.t36, M.c1.t37 }
    packet P28 id 56 group 0 { M.c2.t39, M.c0.t37, M.c1.t38 }
    packet P27 id 54 group 1 { M.c2.t40, M.c0.t38, M.c1.t39 }
    packet P26 id 52 group 2 { M.c2.t41, M.c0.t39, M.c1.t40 }
    packet P25 id 50 group 3 { M.c2.t42, M.c0.t40, M.c1.t41 }
    packet P24 id 48 group 0 { M.c2.t43, M.c0.t41, M.c1.t42 }
    packet P23 id 46 group 1 { M.c2.t44, M.c0.t42, M.c1.t43 }
    packet P22 id 44 group 2 { M.c2.t45, M.c0.t43, M.c1.t44 }
    packet P21 id 42 group 3 { M.c2.t46, M.c0.t44, M.c1.t45 }
    packet P20 id 40 group 0 { M.c2.t47, M.c0.t45, M.c1.t46 }
    packet P19 id 38 group 1 { M.c2.t48, M.c0.t46, M.c1.t47 }
    packet P18 id 36 group 2 { M.c2.t49, M.c0.t47, M.c1.t48 }
    packet P17 id 34 group 3 { M.c2.t50, M.c0.t48, M.c1.t49 }
    packet P16 id 32 group 0 { M.c2.t51, M.c0.t49, M.c1.t50 }
    packet P15 id 30 group 1 { M.c2.t52, M.c0.t50, M.c1.t51 }
    packet P14 id 28 group 2 { M.c2.t53, M.c0.t51, M.c1.t52 }
    packet P13 id 26 group 3 { M.c2.t54, M.c0.t52, M.c1.t53 }
    packet P12 id 24 group 0 { M.c2.t55, M.c0.t53, M.c1.t54 }
    packet P11 id 22 group 1 { M.c2.t56, M.c0.t54, M.c1.t55 }
    packet P10 id 20 group 2 { M.c2.t57, M.c0.t55, M.c1.t56 }
    packet P9 id 18 group 3 { M.c2.t58, M.c0.t56, M.c1.t57 }
    packet P8 id 16 group 0 { M.c2.t59, M.c0.t57, M.c1.t58 }
    packet P7 id 14 group 1 { M.c2.t60, M.c0.t58, M.c1.t59 }
    packet P6 id 12 group 2 { M.c2.t61, M.c0.t59, M.c1.t60 }
    packet P5 id 10 group 3 { M.c2.t62, M.c0.t60, M.c1.t61 }
    packet P4 id 8 group 0 { M.c2.t63, M.c0.t61, M.c1.t62 }
    packet P3 id 6 group 1 { M.c2.t64, M.c0.t62, M.c1.t63 }
    packet P2 id 4 group 2 { M.c2.t1, M.c0.t63, M.c1.t64 }
    packet P1 id 2 group 3 { M.c2.t2, M.c0.t64, M.c1.t1 }
  }
}
