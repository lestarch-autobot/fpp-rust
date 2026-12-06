active component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut

  sync command c0 opcode 1008
  event e0 severity activity low id 8 format "e"
  telemetry t0: U32 id 8
  param p0: U32 default 0 id 8 set opcode 5016 save opcode 5017
  product record r0: U32 id 8
  product container k0 id 8
  sync command c1 opcode 1013
  event e1 severity warning high id 13 format "e"
  telemetry t1: U32 id 13
  param p1: U32 default 1 id 13 set opcode 5026 save opcode 5027
  product record r1: U32 id 13
  product container k1 id 13
  sync command c2 opcode 1063
  event e2 severity diagnostic id 63 format "e"
  telemetry t2: U32 id 63
  param p2: U32 default 2 id 63 set opcode 5126 save opcode 5127
  product record r2: U32 id 63
  product container k2 id 63
  sync command c3 opcode 1190
  event e3 severity activity low id 190 format "e"
  telemetry t3: U32 id 190
  param p3: U32 default 3 id 190 set opcode 5380 save opcode 5381
  product record r3: U32 id 190
  product container k3 id 190
  sync command c4 opcode 1232
  event e4 severity warning high id 232 format "e"
  telemetry t4: U32 id 232
  param p4: U32 default 4 id 232 set opcode 5464 save opcode 5465
  product record r4: U32 id 232
  product container k4 id 232
  sync command c5 opcode 1065
  event e5 severity activity low id 65 format "e"
  telemetry t5: U32 id 65
  param p5: U32 default 5 id 65 set opcode 5130 save opcode 5131
  product record r5: U32 id 65
  product container k5 id 65
  sync command c6 opcode 1004
  event e6 severity activity high id 4 format "e"
  telemetry t6: U32 id 4
  param p6: U32 default 6 id 4 set opcode 5008 save opcode 5009
  product record r6: U32 id 4
  product container k6 id 4
  sync command c7 opcode 1082
  event e7 severity warning high id 82 format "e"
  telemetry t7: U32 id 82
  param p7: U32 default 7 id 82 set opcode 5164 save opcode 5165
  product record r7: U32 id 82
  product container k7 id 82
  sync command c8 opcode 1048
  event e8 severity command id 48 format "e"
  telemetry t8: U32 id 48
  param p8: U32 default 8 id 48 set opcode 5096 save opcode 5097
  product record r8: U32 id 48
  product container k8 id 48
  sync command c9 opcode 1206
  event e9 severity warning high id 206 format "e"
  telemetry t9: U32 id 206
  param p9: U32 default 9 id 206 set opcode 5412 save opcode 5413
  product record r9: U32 id 206
  product container k9 id 206
  sync command c10 opcode 1061
  event e10 severity activity low id 61 format "e"
  telemetry t10: U32 id 61
  param p10: U32 default 10 id 61 set opcode 5122 save opcode 5123
  product record r10: U32 id 61
  product container k10 id 61
  sync command c11 opcode 1119
  event e11 severity command id 119 format "e"
  telemetry t11: U32 id 119
  param p11: U32 default 11 id 119 set opcode 5238 save opcode 5239
  product record r11: U32 id 119
  product container k11 id 119
  sync command c12 opcode 1164
  event e12 severity fatal id 164 format "e"
  telemetry t12: U32 id 164
  param p12: U32 default 12 id 164 set opcode 5328 save opcode 5329
  product record r12: U32 id 164
  product container k12 id 164
  sync command c13 opcode 1239
  event e13 severity diagnostic id 239 format "e"
  telemetry t13: U32 id 239
  param p13: U32 default 13 id 239 set opcode 5478 save opcode 5479
  product record r13: U32 id 239
  product container k13 id 239
  sync command c14 opcode 1058
  event e14 severity warning high id 58 format "e"
  telemetry t14: U32 id 58
  param p14: U32 default 14 id 58 set opcode 5116 save opcode 5117
  product record r14: U32 id 58
  product container k14 id 58
  sync command c15 opcode 1226
  event e15 severity activity high id 226 format "e"
  telemetry t15: U32 id 226
  param p15: U32 default 15 id 226 set opcode 5452 save opcode 5453
  product record r15: U32 id 226
  product container k15 id 226
  sync command c16 opcode 1011
  event e16 severity command id 11 format "e"
  telemetry t16: U32 id 11
  param p16: U32 default 16 id 11 set opcode 5022 save opcode 5023
  product record r16: U32 id 11
  product container k16 id 11
  sync command c17 opcode 1227
  event e17 severity warning high id 227 format "e"
  telemetry t17: U32 id 227
  param p17: U32 default 17 id 227 set opcode 5454 save opcode 5455
  product record r17: U32 id 227
  product container k17 id 227
  sync command c18 opcode 1034
  event e18 severity warning low id 34 format "e"
  telemetry t18: U32 id 34
  param p18: U32 default 18 id 34 set opcode 5068 save opcode 5069
  product record r18: U32 id 34
  product container k18 id 34
  sync command c19 opcode 1115
  event e19 severity diagnostic id 115 format "e"
  telemetry t19: U32 id 115
  param p19: U32 default 19 id 115 set opcode 5230 save opcode 5231
  product record r19: U32 id 115
  product container k19 id 115
  sync command c20 opcode 1159
  event e20 severity warning low id 159 format "e"
  telemetry t20: U32 id 159
  param p20: U32 default 20 id 159 set opcode 5318 save opcode 5319
  product record r20: U32 id 159
  product container k20 id 159
  sync command c21 opcode 1022
  event e21 severity diagnostic id 22 format "e"
  telemetry t21: U32 id 22
  param p21: U32 default 21 id 22 set opcode 5044 save opcode 5045
  product record r21: U32 id 22
  product container k21 id 22
  sync command c22 opcode 1096
  event e22 severity activity low id 96 format "e"
  telemetry t22: U32 id 96
  param p22: U32 default 22 id 96 set opcode 5192 save opcode 5193
  product record r22: U32 id 96
  product container k22 id 96
  sync command c23 opcode 1130
  event e23 severity warning high id 130 format "e"
  telemetry t23: U32 id 130
  param p23: U32 default 23 id 130 set opcode 5260 save opcode 5261
  product record r23: U32 id 130
  product container k23 id 130
  sync command c24 opcode 1055
  event e24 severity diagnostic id 55 format "e"
  telemetry t24: U32 id 55
  param p24: U32 default 24 id 55 set opcode 5110 save opcode 5111
  product record r24: U32 id 55
  product container k24 id 55
  sync command c25 opcode 1174
  event e25 severity activity low id 174 format "e"
  telemetry t25: U32 id 174
  param p25: U32 default 25 id 174 set opcode 5348 save opcode 5349
  product record r25: U32 id 174
  product container k25 id 174
  sync command c26 opcode 1236
  event e26 severity diagnostic id 236 format "e"
  telemetry t26: U32 id 236
  param p26: U32 default 26 id 236 set opcode 5472 save opcode 5473
  product record r26: U32 id 236
  product container k26 id 236
  sync command c27 opcode 1248
  event e27 severity warning low id 248 format "e"
  telemetry t27: U32 id 248
  param p27: U32 default 27 id 248 set opcode 5496 save opcode 5497
  product record r27: U32 id 248
  product container k27 id 248
  sync command c28 opcode 1108
  event e28 severity warning high id 108 format "e"
  telemetry t28: U32 id 108
  param p28: U32 default 28 id 108 set opcode 5216 save opcode 5217
  product record r28: U32 id 108
  product container k28 id 108
  sync command c29 opcode 1155
  event e29 severity fatal id 155 format "e"
  telemetry t29: U32 id 155
  param p29: U32 default 29 id 155 set opcode 5310 save opcode 5311
  product record r29: U32 id 155
  product container k29 id 155
  sync command c30 opcode 1044
  event e30 severity command id 44 format "e"
  telemetry t30: U32 id 44
  param p30: U32 default 30 id 44 set opcode 5088 save opcode 5089
  product record r30: U32 id 44
  product container k30 id 44
  sync command c31 opcode 1040
  event e31 severity activity high id 40 format "e"
  telemetry t31: U32 id 40
  param p31: U32 default 31 id 40 set opcode 5080 save opcode 5081
  product record r31: U32 id 40
  product container k31 id 40
  sync command c32 opcode 1018
  event e32 severity activity high id 18 format "e"
  telemetry t32: U32 id 18
  param p32: U32 default 32 id 18 set opcode 5036 save opcode 5037
  product record r32: U32 id 18
  product container k32 id 18
  sync command c33 opcode 1209
  event e33 severity fatal id 209 format "e"
  telemetry t33: U32 id 209
  param p33: U32 default 33 id 209 set opcode 5418 save opcode 5419
  product record r33: U32 id 209
  product container k33 id 209
  sync command c34 opcode 1097
  event e34 severity activity low id 97 format "e"
  telemetry t34: U32 id 97
  param p34: U32 default 34 id 97 set opcode 5194 save opcode 5195
  product record r34: U32 id 97
  product container k34 id 97
  sync command c35 opcode 1112
  event e35 severity diagnostic id 112 format "e"
  telemetry t35: U32 id 112
  param p35: U32 default 35 id 112 set opcode 5224 save opcode 5225
  product record r35: U32 id 112
  product container k35 id 112
  sync command c36 opcode 1007
  event e36 severity activity low id 7 format "e"
  telemetry t36: U32 id 7
  param p36: U32 default 36 id 7 set opcode 5014 save opcode 5015
  product record r36: U32 id 7
  product container k36 id 7
  sync command c37 opcode 1006
  event e37 severity fatal id 6 format "e"
  telemetry t37: U32 id 6
  param p37: U32 default 37 id 6 set opcode 5012 save opcode 5013
  product record r37: U32 id 6
  product container k37 id 6
  sync command c38 opcode 1135
  event e38 severity warning high id 135 format "e"
  telemetry t38: U32 id 135
  param p38: U32 default 38 id 135 set opcode 5270 save opcode 5271
  product record r38: U32 id 135
  product container k38 id 135
  sync command c39 opcode 1102
  event e39 severity command id 102 format "e"
  telemetry t39: U32 id 102
  param p39: U32 default 39 id 102 set opcode 5204 save opcode 5205
  product record r39: U32 id 102
  product container k39 id 102
  sync command c40 opcode 1009
  event e40 severity activity low id 9 format "e"
  telemetry t40: U32 id 9
  param p40: U32 default 40 id 9 set opcode 5018 save opcode 5019
  product record r40: U32 id 9
  product container k40 id 9
  sync command c41 opcode 1123
  event e41 severity warning high id 123 format "e"
  telemetry t41: U32 id 123
  param p41: U32 default 41 id 123 set opcode 5246 save opcode 5247
  product record r41: U32 id 123
  product container k41 id 123
  sync command c42 opcode 1051
  event e42 severity activity low id 51 format "e"
  telemetry t42: U32 id 51
  param p42: U32 default 42 id 51 set opcode 5102 save opcode 5103
  product record r42: U32 id 51
  product container k42 id 51
  sync command c43 opcode 1083
  event e43 severity diagnostic id 83 format "e"
  telemetry t43: U32 id 83
  param p43: U32 default 43 id 83 set opcode 5166 save opcode 5167
  product record r43: U32 id 83
  product container k43 id 83
  sync command c44 opcode 1053
  event e44 severity command id 53 format "e"
  telemetry t44: U32 id 53
  param p44: U32 default 44 id 53 set opcode 5106 save opcode 5107
  product record r44: U32 id 53
  product container k44 id 53
  sync command c45 opcode 1121
  event e45 severity fatal id 121 format "e"
  telemetry t45: U32 id 121
  param p45: U32 default 45 id 121 set opcode 5242 save opcode 5243
  product record r45: U32 id 121
  product container k45 id 121
  sync command c46 opcode 1158
  event e46 severity warning low id 158 format "e"
  telemetry t46: U32 id 158
  param p46: U32 default 46 id 158 set opcode 5316 save opcode 5317
  product record r46: U32 id 158
  product container k46 id 158
  sync command c47 opcode 1127
  event e47 severity diagnostic id 127 format "e"
  telemetry t47: U32 id 127
  param p47: U32 default 47 id 127 set opcode 5254 save opcode 5255
  product record r47: U32 id 127
  product container k47 id 127
  sync command c48 opcode 1105
  event e48 severity command id 105 format "e"
  telemetry t48: U32 id 105
  param p48: U32 default 48 id 105 set opcode 5210 save opcode 5211
  product record r48: U32 id 105
  product container k48 id 105
  sync command c49 opcode 1224
  event e49 severity fatal id 224 format "e"
  telemetry t49: U32 id 224
  param p49: U32 default 49 id 224 set opcode 5448 save opcode 5449
  product record r49: U32 id 224
  product container k49 id 224
  sync command c50 opcode 1059
  event e50 severity fatal id 59 format "e"
  telemetry t50: U32 id 59
  param p50: U32 default 50 id 59 set opcode 5118 save opcode 5119
  product record r50: U32 id 59
  product container k50 id 59
  sync command c51 opcode 1233
  event e51 severity activity low id 233 format "e"
  telemetry t51: U32 id 233
  param p51: U32 default 51 id 233 set opcode 5466 save opcode 5467
  product record r51: U32 id 233
  product container k51 id 233
  sync command c52 opcode 1247
  event e52 severity command id 247 format "e"
  telemetry t52: U32 id 247
  param p52: U32 default 52 id 247 set opcode 5494 save opcode 5495
  product record r52: U32 id 247
  product container k52 id 247
  sync command c53 opcode 1192
  event e53 severity warning low id 192 format "e"
  telemetry t53: U32 id 192
  param p53: U32 default 53 id 192 set opcode 5384 save opcode 5385
  product record r53: U32 id 192
  product container k53 id 192
  sync command c54 opcode 1139
  event e54 severity warning low id 139 format "e"
  telemetry t54: U32 id 139
  param p54: U32 default 54 id 139 set opcode 5278 save opcode 5279
  product record r54: U32 id 139
  product container k54 id 139
  sync command c55 opcode 1056
  event e55 severity warning high id 56 format "e"
  telemetry t55: U32 id 56
  param p55: U32 default 55 id 56 set opcode 5112 save opcode 5113
  product record r55: U32 id 56
  product container k55 id 56
  sync command c56 opcode 1118
  event e56 severity command id 118 format "e"
  telemetry t56: U32 id 118
  param p56: U32 default 56 id 118 set opcode 5236 save opcode 5237
  product record r56: U32 id 118
  product container k56 id 118
  sync command c57 opcode 1015
  event e57 severity activity high id 15 format "e"
  telemetry t57: U32 id 15
  param p57: U32 default 57 id 15 set opcode 5030 save opcode 5031
  product record r57: U32 id 15
  product container k57 id 15
  sync command c58 opcode 1169
  event e58 severity warning low id 169 format "e"
  telemetry t58: U32 id 169
  param p58: U32 default 58 id 169 set opcode 5338 save opcode 5339
  product record r58: U32 id 169
  product container k58 id 169
  sync command c59 opcode 1237
  event e59 severity warning low id 237 format "e"
  telemetry t59: U32 id 237
  param p59: U32 default 59 id 237 set opcode 5474 save opcode 5475
  product record r59: U32 id 237
  product container k59 id 237
  sync command c60 opcode 1220
  event e60 severity warning low id 220 format "e"
  telemetry t60: U32 id 220
  param p60: U32 default 60 id 220 set opcode 5440 save opcode 5441
  product record r60: U32 id 220
  product container k60 id 220
  sync command c61 opcode 1066
  event e61 severity command id 66 format "e"
  telemetry t61: U32 id 66
  param p61: U32 default 61 id 66 set opcode 5132 save opcode 5133
  product record r61: U32 id 66
  product container k61 id 66
  sync command c62 opcode 1033
  event e62 severity activity high id 33 format "e"
  telemetry t62: U32 id 33
  param p62: U32 default 62 id 33 set opcode 5066 save opcode 5067
  product record r62: U32 id 33
  product container k62 id 33
  sync command c63 opcode 1245
  event e63 severity activity high id 245 format "e"
  telemetry t63: U32 id 245
  param p63: U32 default 63 id 245 set opcode 5490 save opcode 5491
  product record r63: U32 id 245
  product container k63 id 245
}
instance c0: C base id 2800000 queue size 10
instance c1: C base id 3900000 queue size 10
instance c2: C base id 300000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets GN {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets aqj_WmqfmGdM {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets G {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets Hx_DW {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets w {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets kcwMb {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets PL {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets j {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets BC {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets Q {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets p {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
  telemetry packets jjp {
    packet Qz id 20253 group 2 { c0.t40
 c1.t39 
 c0.t40 }
    packet x id 35186 group 0 { c1.t39
 c2.t63 
 c1.t39 }
    packet fYHOPULSBOgF id 55262 group 4 { c2.t57
 c1.t19 
 c2.t57 }
    packet VRZQs id 20158 group 3 { c1.t43
 c0.t33 
 c1.t43 }
    packet g id 54703 group 0 { c0.t26
 c1.t29 
 c0.t26 }
    packet XNDr_ id 13053 group 0 { c2.t50
 c2.t16 
 c2.t50 }
    packet llP id 48654 group 1 { c2.t20
 c2.t47 
 c2.t20 }
    packet DCAQNlLLNvBv id 15578 group 3 { c0.t21
 c0.t36 
 c0.t21 }
    packet VQzza id 10640 group 3 { c2.t63
 c0.t24 
 c2.t63 }
    packet N id 58743 group 4 { c1.t30
 c0.t19 
 c1.t30 }
    packet yg id 39627 group 2 { c1.t26
 c2.t61 
 c1.t26 }
    packet l id 26837 group 1 { c2.t55
 c2.t4 
 c2.t55 }
    packet qSb id 52260 group 4 { c1.t16
 c0.t35 
 c1.t16 }
    packet DMlgnlDTGMyG id 13903 group 4 { c2.t36
 c0.t6 
 c2.t36 }
    packet IIamzpJjIPmk id 39128 group 4 { c2.t45
 c1.t12 
 c2.t45 }
    packet G id 3670 group 0 { c1.t19
 c2.t11 
 c1.t19 }
    packet qt id 38698 group 4 { c0.t58
 c2.t40 
 c0.t58 }
    packet gWk id 19229 group 0 { c1.t11
 c0.t57 
 c1.t11 }
    packet tHrvDtCDgjZM id 44391 group 4 { c0.t29
 c0.t32 
 c0.t29 }
    packet YS id 50227 group 2 { c1.t59
 c0.t3 
 c1.t59 }
    packet YA id 65322 group 2 { c2.t22
 c2.t43 
 c2.t22 }
    packet S id 43046 group 2 { c2.t37
 c0.t13 
 c2.t37 }
    packet HCA id 51317 group 3 { c0.t33
 c0.t27 
 c0.t33 }
    packet Zcw id 3299 group 2 { c1.t38
 c1.t49 
 c1.t38 }
    packet era id 39824 group 3 { c0.t22
 c1.t60 
 c0.t22 }
    packet ZkPrb id 59287 group 3 { c2.t3
 c0.t37 
 c2.t3 }
    packet YfEOHTdQhcPs id 63172 group 1 { c1.t4
 c1.t58 
 c1.t4 }
    packet Lc id 23995 group 0 { c0.t16
 c2.t6 
 c0.t16 }
    packet TD id 20879 group 4 { c0.t53
 c2.t50 
 c0.t53 }
    packet KIbB_IVchs_X id 31106 group 2 { c1.t29
 c1.t16 
 c1.t29 }
    packet ui id 6908 group 3 { c1.t45
 c1.t59 
 c1.t45 }
    packet XtB id 40895 group 0 { c2.t29
 c1.t4 
 c2.t29 }
    packet Zm id 53066 group 3 { c1.t32
 c2.t42 
 c1.t32 }
    packet I id 4552 group 0 { c2.t42
 c0.t54 
 c2.t42 }
    packet GQHGR id 52392 group 1 { c2.t27
 c2.t44 
 c2.t27 }
    packet wn id 29725 group 2 { c2.t35
 c1.t44 
 c2.t35 }
    packet JlX id 45907 group 3 { c2.t16
 c0.t39 
 c2.t16 }
    packet gR id 51091 group 3 { c1.t50
 c2.t49 
 c1.t50 }
    packet B id 14614 group 4 { c0.t51
 c2.t23 
 c0.t51 }
    packet sc id 10243 group 1 { c2.t15
 c1.t36 
 c2.t15 }
    packet lD id 45409 group 4 { c0.t54
 c2.t39 
 c0.t54 }
    packet zA id 14289 group 3 { c2.t25
 c1.t25 
 c2.t25 }
    packet NjW id 15639 group 1 { c2.t28
 c1.t56 
 c2.t28 }
    packet JGYGE id 27687 group 0 { c2.t47
 c0.t18 
 c2.t47 }
    packet q id 60542 group 1 { c1.t0
 c0.t5 
 c1.t0 }
    packet Y id 15969 group 4 { c1.t23
 c0.t55 
 c1.t23 }
    packet K id 9007 group 0 { c2.t17
 c1.t3 
 c2.t17 }
    packet sIf id 14525 group 2 { c2.t44
 c1.t22 
 c2.t44 }
    packet Q id 41965 group 4 { c0.t50
 c0.t31 
 c0.t50 }
    packet TZTbE id 59191 group 2 { c0.t17
 c2.t14 
 c0.t17 }
    packet o id 8921 group 1 { c0.t36
 c1.t18 
 c0.t36 }
    packet Yh id 15435 group 2 { c2.t32
 c0.t41 
 c2.t32 }
    packet krt id 56206 group 0 { c2.t60
 c1.t34 
 c2.t60 }
    packet fc id 667 group 1 { c1.t53
 c1.t24 
 c1.t53 }
    packet EgnBJ id 63825 group 1 { c1.t44
 c2.t18 
 c1.t44 }
    packet sK id 33848 group 4 { c0.t62
 c2.t57 
 c0.t62 }
    packet QLWOK id 18487 group 2 { c1.t55
 c1.t30 
 c1.t55 }
    packet vleEOQkcNZcs id 6769 group 4 { c0.t24
 c0.t58 
 c0.t24 }
    packet QwKip id 63703 group 1 { c0.t2
 c1.t38 
 c0.t2 }
    packet V id 43363 group 2 { c1.t15
 c1.t45 
 c1.t15 }
    packet WOJNK id 41491 group 4 { c0.t61
 c1.t50 
 c0.t61 }
    packet DTFIR id 3972 group 2 { c0.t39
 c1.t0 
 c0.t39 }
    packet dJYPrDFKrfPM id 20229 group 4 { c1.t2
 c2.t32 
 c1.t2 }
    packet zU id 64311 group 4 { c2.t9
 c0.t2 
 c2.t9 }
  } omit {
    c2.t1
    c1.t8
    c0.t9
    c0.t20
    c0.t49
    c2.t58
    c2.t46
    c0.t48
    c1.t5
    c1.t54
    c2.t54
    c2.t59
    c1.t28
    c0.t1
    c0.t11
    c0.t10
    c0.t7
    c0.t44
    c2.t19
    c0.t0
    c1.t37
    c1.t62
    c1.t9
    c0.t42
    c0.t46
    c2.t5
    c2.t48
    c0.t59
    c2.t52
    c2.t56
    c0.t8
    c0.t25
    c1.t61
    c1.t35
    c1.t14
    c0.t52
    c1.t13
    c1.t1
    c1.t7
    c1.t63
    c2.t2
    c1.t31
    c1.t41
    c1.t17
    c1.t42
    c1.t33
    c0.t47
    c2.t31
    c2.t0
    c1.t46
    c0.t43
    c1.t21
    c1.t20
    c1.t40
    c2.t12
    c2.t51
    c0.t34
    c2.t41
    c0.t60
    c1.t6
    c2.t26
    c2.t38
    c0.t14
    c0.t45
    c1.t47
    c2.t33
    c0.t12
    c0.t15
    c2.t34
    c2.t53
    c0.t56
    c2.t13
    c1.t52
    c0.t30
    c2.t21
    c0.t23
    c1.t48
    c1.t51
    c2.t24
    c1.t27
    c1.t10
    c2.t30
    c2.t8
    c0.t4
    c1.t57
    c2.t7
    c0.t38
    c2.t10
    c0.t28
    c0.t63
    c2.t62
  }
}
