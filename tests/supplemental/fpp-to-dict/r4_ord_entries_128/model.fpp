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

  sync command c0 opcode 1292
  event e0 severity warning low id 292 format "e"
  telemetry t0: U32 id 292
  param p0: U32 default 0 id 292 set opcode 5584 save opcode 5585
  product record r0: U32 id 292
  product container k0 id 292
  sync command c1 opcode 1202
  event e1 severity warning high id 202 format "e"
  telemetry t1: U32 id 202
  param p1: U32 default 1 id 202 set opcode 5404 save opcode 5405
  product record r1: U32 id 202
  product container k1 id 202
  sync command c2 opcode 1128
  event e2 severity activity high id 128 format "e"
  telemetry t2: U32 id 128
  param p2: U32 default 2 id 128 set opcode 5256 save opcode 5257
  product record r2: U32 id 128
  product container k2 id 128
  sync command c3 opcode 1484
  event e3 severity activity low id 484 format "e"
  telemetry t3: U32 id 484
  param p3: U32 default 3 id 484 set opcode 5968 save opcode 5969
  product record r3: U32 id 484
  product container k3 id 484
  sync command c4 opcode 1399
  event e4 severity warning high id 399 format "e"
  telemetry t4: U32 id 399
  param p4: U32 default 4 id 399 set opcode 5798 save opcode 5799
  product record r4: U32 id 399
  product container k4 id 399
  sync command c5 opcode 1052
  event e5 severity warning low id 52 format "e"
  telemetry t5: U32 id 52
  param p5: U32 default 5 id 52 set opcode 5104 save opcode 5105
  product record r5: U32 id 52
  product container k5 id 52
  sync command c6 opcode 1465
  event e6 severity activity low id 465 format "e"
  telemetry t6: U32 id 465
  param p6: U32 default 6 id 465 set opcode 5930 save opcode 5931
  product record r6: U32 id 465
  product container k6 id 465
  sync command c7 opcode 1402
  event e7 severity warning low id 402 format "e"
  telemetry t7: U32 id 402
  param p7: U32 default 7 id 402 set opcode 5804 save opcode 5805
  product record r7: U32 id 402
  product container k7 id 402
  sync command c8 opcode 1391
  event e8 severity warning high id 391 format "e"
  telemetry t8: U32 id 391
  param p8: U32 default 8 id 391 set opcode 5782 save opcode 5783
  product record r8: U32 id 391
  product container k8 id 391
  sync command c9 opcode 1126
  event e9 severity activity low id 126 format "e"
  telemetry t9: U32 id 126
  param p9: U32 default 9 id 126 set opcode 5252 save opcode 5253
  product record r9: U32 id 126
  product container k9 id 126
  sync command c10 opcode 1107
  event e10 severity diagnostic id 107 format "e"
  telemetry t10: U32 id 107
  param p10: U32 default 10 id 107 set opcode 5214 save opcode 5215
  product record r10: U32 id 107
  product container k10 id 107
  sync command c11 opcode 1167
  event e11 severity fatal id 167 format "e"
  telemetry t11: U32 id 167
  param p11: U32 default 11 id 167 set opcode 5334 save opcode 5335
  product record r11: U32 id 167
  product container k11 id 167
  sync command c12 opcode 1418
  event e12 severity fatal id 418 format "e"
  telemetry t12: U32 id 418
  param p12: U32 default 12 id 418 set opcode 5836 save opcode 5837
  product record r12: U32 id 418
  product container k12 id 418
  sync command c13 opcode 1445
  event e13 severity command id 445 format "e"
  telemetry t13: U32 id 445
  param p13: U32 default 13 id 445 set opcode 5890 save opcode 5891
  product record r13: U32 id 445
  product container k13 id 445
  sync command c14 opcode 1204
  event e14 severity fatal id 204 format "e"
  telemetry t14: U32 id 204
  param p14: U32 default 14 id 204 set opcode 5408 save opcode 5409
  product record r14: U32 id 204
  product container k14 id 204
  sync command c15 opcode 1185
  event e15 severity fatal id 185 format "e"
  telemetry t15: U32 id 185
  param p15: U32 default 15 id 185 set opcode 5370 save opcode 5371
  product record r15: U32 id 185
  product container k15 id 185
  sync command c16 opcode 1213
  event e16 severity diagnostic id 213 format "e"
  telemetry t16: U32 id 213
  param p16: U32 default 16 id 213 set opcode 5426 save opcode 5427
  product record r16: U32 id 213
  product container k16 id 213
  sync command c17 opcode 1468
  event e17 severity fatal id 468 format "e"
  telemetry t17: U32 id 468
  param p17: U32 default 17 id 468 set opcode 5936 save opcode 5937
  product record r17: U32 id 468
  product container k17 id 468
  sync command c18 opcode 1517
  event e18 severity activity low id 517 format "e"
  telemetry t18: U32 id 517
  param p18: U32 default 18 id 517 set opcode 6034 save opcode 6035
  product record r18: U32 id 517
  product container k18 id 517
  sync command c19 opcode 1388
  event e19 severity activity low id 388 format "e"
  telemetry t19: U32 id 388
  param p19: U32 default 19 id 388 set opcode 5776 save opcode 5777
  product record r19: U32 id 388
  product container k19 id 388
  sync command c20 opcode 1122
  event e20 severity warning high id 122 format "e"
  telemetry t20: U32 id 122
  param p20: U32 default 20 id 122 set opcode 5244 save opcode 5245
  product record r20: U32 id 122
  product container k20 id 122
  sync command c21 opcode 1091
  event e21 severity diagnostic id 91 format "e"
  telemetry t21: U32 id 91
  param p21: U32 default 21 id 91 set opcode 5182 save opcode 5183
  product record r21: U32 id 91
  product container k21 id 91
  sync command c22 opcode 1326
  event e22 severity command id 326 format "e"
  telemetry t22: U32 id 326
  param p22: U32 default 22 id 326 set opcode 5652 save opcode 5653
  product record r22: U32 id 326
  product container k22 id 326
  sync command c23 opcode 1208
  event e23 severity activity low id 208 format "e"
  telemetry t23: U32 id 208
  param p23: U32 default 23 id 208 set opcode 5416 save opcode 5417
  product record r23: U32 id 208
  product container k23 id 208
  sync command c24 opcode 1515
  event e24 severity activity low id 515 format "e"
  telemetry t24: U32 id 515
  param p24: U32 default 24 id 515 set opcode 6030 save opcode 6031
  product record r24: U32 id 515
  product container k24 id 515
  sync command c25 opcode 1037
  event e25 severity diagnostic id 37 format "e"
  telemetry t25: U32 id 37
  param p25: U32 default 25 id 37 set opcode 5074 save opcode 5075
  product record r25: U32 id 37
  product container k25 id 37
  sync command c26 opcode 1165
  event e26 severity fatal id 165 format "e"
  telemetry t26: U32 id 165
  param p26: U32 default 26 id 165 set opcode 5330 save opcode 5331
  product record r26: U32 id 165
  product container k26 id 165
  sync command c27 opcode 1254
  event e27 severity warning low id 254 format "e"
  telemetry t27: U32 id 254
  param p27: U32 default 27 id 254 set opcode 5508 save opcode 5509
  product record r27: U32 id 254
  product container k27 id 254
  sync command c28 opcode 1482
  event e28 severity activity high id 482 format "e"
  telemetry t28: U32 id 482
  param p28: U32 default 28 id 482 set opcode 5964 save opcode 5965
  product record r28: U32 id 482
  product container k28 id 482
  sync command c29 opcode 1260
  event e29 severity activity high id 260 format "e"
  telemetry t29: U32 id 260
  param p29: U32 default 29 id 260 set opcode 5520 save opcode 5521
  product record r29: U32 id 260
  product container k29 id 260
  sync command c30 opcode 1421
  event e30 severity activity high id 421 format "e"
  telemetry t30: U32 id 421
  param p30: U32 default 30 id 421 set opcode 5842 save opcode 5843
  product record r30: U32 id 421
  product container k30 id 421
  sync command c31 opcode 1089
  event e31 severity warning high id 89 format "e"
  telemetry t31: U32 id 89
  param p31: U32 default 31 id 89 set opcode 5178 save opcode 5179
  product record r31: U32 id 89
  product container k31 id 89
  sync command c32 opcode 1084
  event e32 severity fatal id 84 format "e"
  telemetry t32: U32 id 84
  param p32: U32 default 32 id 84 set opcode 5168 save opcode 5169
  product record r32: U32 id 84
  product container k32 id 84
  sync command c33 opcode 1072
  event e33 severity activity low id 72 format "e"
  telemetry t33: U32 id 72
  param p33: U32 default 33 id 72 set opcode 5144 save opcode 5145
  product record r33: U32 id 72
  product container k33 id 72
  sync command c34 opcode 1502
  event e34 severity command id 502 format "e"
  telemetry t34: U32 id 502
  param p34: U32 default 34 id 502 set opcode 6004 save opcode 6005
  product record r34: U32 id 502
  product container k34 id 502
  sync command c35 opcode 1129
  event e35 severity warning low id 129 format "e"
  telemetry t35: U32 id 129
  param p35: U32 default 35 id 129 set opcode 5258 save opcode 5259
  product record r35: U32 id 129
  product container k35 id 129
  sync command c36 opcode 1443
  event e36 severity warning high id 443 format "e"
  telemetry t36: U32 id 443
  param p36: U32 default 36 id 443 set opcode 5886 save opcode 5887
  product record r36: U32 id 443
  product container k36 id 443
  sync command c37 opcode 1137
  event e37 severity warning high id 137 format "e"
  telemetry t37: U32 id 137
  param p37: U32 default 37 id 137 set opcode 5274 save opcode 5275
  product record r37: U32 id 137
  product container k37 id 137
  sync command c38 opcode 1466
  event e38 severity fatal id 466 format "e"
  telemetry t38: U32 id 466
  param p38: U32 default 38 id 466 set opcode 5932 save opcode 5933
  product record r38: U32 id 466
  product container k38 id 466
  sync command c39 opcode 1175
  event e39 severity command id 175 format "e"
  telemetry t39: U32 id 175
  param p39: U32 default 39 id 175 set opcode 5350 save opcode 5351
  product record r39: U32 id 175
  product container k39 id 175
  sync command c40 opcode 1452
  event e40 severity command id 452 format "e"
  telemetry t40: U32 id 452
  param p40: U32 default 40 id 452 set opcode 5904 save opcode 5905
  product record r40: U32 id 452
  product container k40 id 452
  sync command c41 opcode 1317
  event e41 severity diagnostic id 317 format "e"
  telemetry t41: U32 id 317
  param p41: U32 default 41 id 317 set opcode 5634 save opcode 5635
  product record r41: U32 id 317
  product container k41 id 317
  sync command c42 opcode 1451
  event e42 severity command id 451 format "e"
  telemetry t42: U32 id 451
  param p42: U32 default 42 id 451 set opcode 5902 save opcode 5903
  product record r42: U32 id 451
  product container k42 id 451
  sync command c43 opcode 1238
  event e43 severity command id 238 format "e"
  telemetry t43: U32 id 238
  param p43: U32 default 43 id 238 set opcode 5476 save opcode 5477
  product record r43: U32 id 238
  product container k43 id 238
  sync command c44 opcode 1264
  event e44 severity activity low id 264 format "e"
  telemetry t44: U32 id 264
  param p44: U32 default 44 id 264 set opcode 5528 save opcode 5529
  product record r44: U32 id 264
  product container k44 id 264
  sync command c45 opcode 1300
  event e45 severity diagnostic id 300 format "e"
  telemetry t45: U32 id 300
  param p45: U32 default 45 id 300 set opcode 5600 save opcode 5601
  product record r45: U32 id 300
  product container k45 id 300
  sync command c46 opcode 1339
  event e46 severity diagnostic id 339 format "e"
  telemetry t46: U32 id 339
  param p46: U32 default 46 id 339 set opcode 5678 save opcode 5679
  product record r46: U32 id 339
  product container k46 id 339
  sync command c47 opcode 1065
  event e47 severity warning low id 65 format "e"
  telemetry t47: U32 id 65
  param p47: U32 default 47 id 65 set opcode 5130 save opcode 5131
  product record r47: U32 id 65
  product container k47 id 65
  sync command c48 opcode 1001
  event e48 severity diagnostic id 1 format "e"
  telemetry t48: U32 id 1
  param p48: U32 default 48 id 1 set opcode 5002 save opcode 5003
  product record r48: U32 id 1
  product container k48 id 1
  sync command c49 opcode 1289
  event e49 severity fatal id 289 format "e"
  telemetry t49: U32 id 289
  param p49: U32 default 49 id 289 set opcode 5578 save opcode 5579
  product record r49: U32 id 289
  product container k49 id 289
  sync command c50 opcode 1318
  event e50 severity activity low id 318 format "e"
  telemetry t50: U32 id 318
  param p50: U32 default 50 id 318 set opcode 5636 save opcode 5637
  product record r50: U32 id 318
  product container k50 id 318
  sync command c51 opcode 1086
  event e51 severity command id 86 format "e"
  telemetry t51: U32 id 86
  param p51: U32 default 51 id 86 set opcode 5172 save opcode 5173
  product record r51: U32 id 86
  product container k51 id 86
  sync command c52 opcode 1049
  event e52 severity command id 49 format "e"
  telemetry t52: U32 id 49
  param p52: U32 default 52 id 49 set opcode 5098 save opcode 5099
  product record r52: U32 id 49
  product container k52 id 49
  sync command c53 opcode 1424
  event e53 severity warning low id 424 format "e"
  telemetry t53: U32 id 424
  param p53: U32 default 53 id 424 set opcode 5848 save opcode 5849
  product record r53: U32 id 424
  product container k53 id 424
  sync command c54 opcode 1338
  event e54 severity activity high id 338 format "e"
  telemetry t54: U32 id 338
  param p54: U32 default 54 id 338 set opcode 5676 save opcode 5677
  product record r54: U32 id 338
  product container k54 id 338
  sync command c55 opcode 1498
  event e55 severity fatal id 498 format "e"
  telemetry t55: U32 id 498
  param p55: U32 default 55 id 498 set opcode 5996 save opcode 5997
  product record r55: U32 id 498
  product container k55 id 498
  sync command c56 opcode 1314
  event e56 severity command id 314 format "e"
  telemetry t56: U32 id 314
  param p56: U32 default 56 id 314 set opcode 5628 save opcode 5629
  product record r56: U32 id 314
  product container k56 id 314
  sync command c57 opcode 1375
  event e57 severity diagnostic id 375 format "e"
  telemetry t57: U32 id 375
  param p57: U32 default 57 id 375 set opcode 5750 save opcode 5751
  product record r57: U32 id 375
  product container k57 id 375
  sync command c58 opcode 1348
  event e58 severity warning high id 348 format "e"
  telemetry t58: U32 id 348
  param p58: U32 default 58 id 348 set opcode 5696 save opcode 5697
  product record r58: U32 id 348
  product container k58 id 348
  sync command c59 opcode 1263
  event e59 severity warning high id 263 format "e"
  telemetry t59: U32 id 263
  param p59: U32 default 59 id 263 set opcode 5526 save opcode 5527
  product record r59: U32 id 263
  product container k59 id 263
  sync command c60 opcode 1154
  event e60 severity command id 154 format "e"
  telemetry t60: U32 id 154
  param p60: U32 default 60 id 154 set opcode 5308 save opcode 5309
  product record r60: U32 id 154
  product container k60 id 154
  sync command c61 opcode 1108
  event e61 severity activity low id 108 format "e"
  telemetry t61: U32 id 108
  param p61: U32 default 61 id 108 set opcode 5216 save opcode 5217
  product record r61: U32 id 108
  product container k61 id 108
  sync command c62 opcode 1057
  event e62 severity command id 57 format "e"
  telemetry t62: U32 id 57
  param p62: U32 default 62 id 57 set opcode 5114 save opcode 5115
  product record r62: U32 id 57
  product container k62 id 57
  sync command c63 opcode 1419
  event e63 severity warning low id 419 format "e"
  telemetry t63: U32 id 419
  param p63: U32 default 63 id 419 set opcode 5838 save opcode 5839
  product record r63: U32 id 419
  product container k63 id 419
  sync command c64 opcode 1113
  event e64 severity diagnostic id 113 format "e"
  telemetry t64: U32 id 113
  param p64: U32 default 64 id 113 set opcode 5226 save opcode 5227
  product record r64: U32 id 113
  product container k64 id 113
  sync command c65 opcode 1124
  event e65 severity command id 124 format "e"
  telemetry t65: U32 id 124
  param p65: U32 default 65 id 124 set opcode 5248 save opcode 5249
  product record r65: U32 id 124
  product container k65 id 124
  sync command c66 opcode 1363
  event e66 severity activity high id 363 format "e"
  telemetry t66: U32 id 363
  param p66: U32 default 66 id 363 set opcode 5726 save opcode 5727
  product record r66: U32 id 363
  product container k66 id 363
  sync command c67 opcode 1106
  event e67 severity activity high id 106 format "e"
  telemetry t67: U32 id 106
  param p67: U32 default 67 id 106 set opcode 5212 save opcode 5213
  product record r67: U32 id 106
  product container k67 id 106
  sync command c68 opcode 1334
  event e68 severity warning low id 334 format "e"
  telemetry t68: U32 id 334
  param p68: U32 default 68 id 334 set opcode 5668 save opcode 5669
  product record r68: U32 id 334
  product container k68 id 334
  sync command c69 opcode 1093
  event e69 severity warning high id 93 format "e"
  telemetry t69: U32 id 93
  param p69: U32 default 69 id 93 set opcode 5186 save opcode 5187
  product record r69: U32 id 93
  product container k69 id 93
  sync command c70 opcode 1174
  event e70 severity command id 174 format "e"
  telemetry t70: U32 id 174
  param p70: U32 default 70 id 174 set opcode 5348 save opcode 5349
  product record r70: U32 id 174
  product container k70 id 174
  sync command c71 opcode 1157
  event e71 severity activity low id 157 format "e"
  telemetry t71: U32 id 157
  param p71: U32 default 71 id 157 set opcode 5314 save opcode 5315
  product record r71: U32 id 157
  product container k71 id 157
  sync command c72 opcode 1018
  event e72 severity warning low id 18 format "e"
  telemetry t72: U32 id 18
  param p72: U32 default 72 id 18 set opcode 5036 save opcode 5037
  product record r72: U32 id 18
  product container k72 id 18
  sync command c73 opcode 1252
  event e73 severity fatal id 252 format "e"
  telemetry t73: U32 id 252
  param p73: U32 default 73 id 252 set opcode 5504 save opcode 5505
  product record r73: U32 id 252
  product container k73 id 252
  sync command c74 opcode 1132
  event e74 severity diagnostic id 132 format "e"
  telemetry t74: U32 id 132
  param p74: U32 default 74 id 132 set opcode 5264 save opcode 5265
  product record r74: U32 id 132
  product container k74 id 132
  sync command c75 opcode 1243
  event e75 severity activity high id 243 format "e"
  telemetry t75: U32 id 243
  param p75: U32 default 75 id 243 set opcode 5486 save opcode 5487
  product record r75: U32 id 243
  product container k75 id 243
  sync command c76 opcode 1335
  event e76 severity command id 335 format "e"
  telemetry t76: U32 id 335
  param p76: U32 default 76 id 335 set opcode 5670 save opcode 5671
  product record r76: U32 id 335
  product container k76 id 335
  sync command c77 opcode 1500
  event e77 severity diagnostic id 500 format "e"
  telemetry t77: U32 id 500
  param p77: U32 default 77 id 500 set opcode 6000 save opcode 6001
  product record r77: U32 id 500
  product container k77 id 500
  sync command c78 opcode 1267
  event e78 severity diagnostic id 267 format "e"
  telemetry t78: U32 id 267
  param p78: U32 default 78 id 267 set opcode 5534 save opcode 5535
  product record r78: U32 id 267
  product container k78 id 267
  sync command c79 opcode 1331
  event e79 severity diagnostic id 331 format "e"
  telemetry t79: U32 id 331
  param p79: U32 default 79 id 331 set opcode 5662 save opcode 5663
  product record r79: U32 id 331
  product container k79 id 331
  sync command c80 opcode 1448
  event e80 severity diagnostic id 448 format "e"
  telemetry t80: U32 id 448
  param p80: U32 default 80 id 448 set opcode 5896 save opcode 5897
  product record r80: U32 id 448
  product container k80 id 448
  sync command c81 opcode 1080
  event e81 severity warning low id 80 format "e"
  telemetry t81: U32 id 80
  param p81: U32 default 81 id 80 set opcode 5160 save opcode 5161
  product record r81: U32 id 80
  product container k81 id 80
  sync command c82 opcode 1104
  event e82 severity activity high id 104 format "e"
  telemetry t82: U32 id 104
  param p82: U32 default 82 id 104 set opcode 5208 save opcode 5209
  product record r82: U32 id 104
  product container k82 id 104
  sync command c83 opcode 1027
  event e83 severity diagnostic id 27 format "e"
  telemetry t83: U32 id 27
  param p83: U32 default 83 id 27 set opcode 5054 save opcode 5055
  product record r83: U32 id 27
  product container k83 id 27
  sync command c84 opcode 1235
  event e84 severity activity low id 235 format "e"
  telemetry t84: U32 id 235
  param p84: U32 default 84 id 235 set opcode 5470 save opcode 5471
  product record r84: U32 id 235
  product container k84 id 235
  sync command c85 opcode 1478
  event e85 severity warning high id 478 format "e"
  telemetry t85: U32 id 478
  param p85: U32 default 85 id 478 set opcode 5956 save opcode 5957
  product record r85: U32 id 478
  product container k85 id 478
  sync command c86 opcode 1258
  event e86 severity activity high id 258 format "e"
  telemetry t86: U32 id 258
  param p86: U32 default 86 id 258 set opcode 5516 save opcode 5517
  product record r86: U32 id 258
  product container k86 id 258
  sync command c87 opcode 1211
  event e87 severity fatal id 211 format "e"
  telemetry t87: U32 id 211
  param p87: U32 default 87 id 211 set opcode 5422 save opcode 5423
  product record r87: U32 id 211
  product container k87 id 211
  sync command c88 opcode 1357
  event e88 severity warning low id 357 format "e"
  telemetry t88: U32 id 357
  param p88: U32 default 88 id 357 set opcode 5714 save opcode 5715
  product record r88: U32 id 357
  product container k88 id 357
  sync command c89 opcode 1330
  event e89 severity fatal id 330 format "e"
  telemetry t89: U32 id 330
  param p89: U32 default 89 id 330 set opcode 5660 save opcode 5661
  product record r89: U32 id 330
  product container k89 id 330
  sync command c90 opcode 1396
  event e90 severity warning high id 396 format "e"
  telemetry t90: U32 id 396
  param p90: U32 default 90 id 396 set opcode 5792 save opcode 5793
  product record r90: U32 id 396
  product container k90 id 396
  sync command c91 opcode 1471
  event e91 severity diagnostic id 471 format "e"
  telemetry t91: U32 id 471
  param p91: U32 default 91 id 471 set opcode 5942 save opcode 5943
  product record r91: U32 id 471
  product container k91 id 471
  sync command c92 opcode 1315
  event e92 severity warning high id 315 format "e"
  telemetry t92: U32 id 315
  param p92: U32 default 92 id 315 set opcode 5630 save opcode 5631
  product record r92: U32 id 315
  product container k92 id 315
  sync command c93 opcode 1255
  event e93 severity diagnostic id 255 format "e"
  telemetry t93: U32 id 255
  param p93: U32 default 93 id 255 set opcode 5510 save opcode 5511
  product record r93: U32 id 255
  product container k93 id 255
  sync command c94 opcode 1226
  event e94 severity activity low id 226 format "e"
  telemetry t94: U32 id 226
  param p94: U32 default 94 id 226 set opcode 5452 save opcode 5453
  product record r94: U32 id 226
  product container k94 id 226
  sync command c95 opcode 1036
  event e95 severity command id 36 format "e"
  telemetry t95: U32 id 36
  param p95: U32 default 95 id 36 set opcode 5072 save opcode 5073
  product record r95: U32 id 36
  product container k95 id 36
  sync command c96 opcode 1223
  event e96 severity diagnostic id 223 format "e"
  telemetry t96: U32 id 223
  param p96: U32 default 96 id 223 set opcode 5446 save opcode 5447
  product record r96: U32 id 223
  product container k96 id 223
  sync command c97 opcode 1082
  event e97 severity warning low id 82 format "e"
  telemetry t97: U32 id 82
  param p97: U32 default 97 id 82 set opcode 5164 save opcode 5165
  product record r97: U32 id 82
  product container k97 id 82
  sync command c98 opcode 1026
  event e98 severity command id 26 format "e"
  telemetry t98: U32 id 26
  param p98: U32 default 98 id 26 set opcode 5052 save opcode 5053
  product record r98: U32 id 26
  product container k98 id 26
  sync command c99 opcode 1042
  event e99 severity activity low id 42 format "e"
  telemetry t99: U32 id 42
  param p99: U32 default 99 id 42 set opcode 5084 save opcode 5085
  product record r99: U32 id 42
  product container k99 id 42
  sync command c100 opcode 1136
  event e100 severity warning high id 136 format "e"
  telemetry t100: U32 id 136
  param p100: U32 default 100 id 136 set opcode 5272 save opcode 5273
  product record r100: U32 id 136
  product container k100 id 136
  sync command c101 opcode 1436
  event e101 severity fatal id 436 format "e"
  telemetry t101: U32 id 436
  param p101: U32 default 101 id 436 set opcode 5872 save opcode 5873
  product record r101: U32 id 436
  product container k101 id 436
  sync command c102 opcode 1474
  event e102 severity command id 474 format "e"
  telemetry t102: U32 id 474
  param p102: U32 default 102 id 474 set opcode 5948 save opcode 5949
  product record r102: U32 id 474
  product container k102 id 474
  sync command c103 opcode 1110
  event e103 severity activity low id 110 format "e"
  telemetry t103: U32 id 110
  param p103: U32 default 103 id 110 set opcode 5220 save opcode 5221
  product record r103: U32 id 110
  product container k103 id 110
  sync command c104 opcode 1316
  event e104 severity warning low id 316 format "e"
  telemetry t104: U32 id 316
  param p104: U32 default 104 id 316 set opcode 5632 save opcode 5633
  product record r104: U32 id 316
  product container k104 id 316
  sync command c105 opcode 1295
  event e105 severity warning low id 295 format "e"
  telemetry t105: U32 id 295
  param p105: U32 default 105 id 295 set opcode 5590 save opcode 5591
  product record r105: U32 id 295
  product container k105 id 295
  sync command c106 opcode 1203
  event e106 severity activity low id 203 format "e"
  telemetry t106: U32 id 203
  param p106: U32 default 106 id 203 set opcode 5406 save opcode 5407
  product record r106: U32 id 203
  product container k106 id 203
  sync command c107 opcode 1021
  event e107 severity diagnostic id 21 format "e"
  telemetry t107: U32 id 21
  param p107: U32 default 107 id 21 set opcode 5042 save opcode 5043
  product record r107: U32 id 21
  product container k107 id 21
  sync command c108 opcode 1192
  event e108 severity activity high id 192 format "e"
  telemetry t108: U32 id 192
  param p108: U32 default 108 id 192 set opcode 5384 save opcode 5385
  product record r108: U32 id 192
  product container k108 id 192
  sync command c109 opcode 1272
  event e109 severity activity low id 272 format "e"
  telemetry t109: U32 id 272
  param p109: U32 default 109 id 272 set opcode 5544 save opcode 5545
  product record r109: U32 id 272
  product container k109 id 272
  sync command c110 opcode 1092
  event e110 severity diagnostic id 92 format "e"
  telemetry t110: U32 id 92
  param p110: U32 default 110 id 92 set opcode 5184 save opcode 5185
  product record r110: U32 id 92
  product container k110 id 92
  sync command c111 opcode 1171
  event e111 severity warning low id 171 format "e"
  telemetry t111: U32 id 171
  param p111: U32 default 111 id 171 set opcode 5342 save opcode 5343
  product record r111: U32 id 171
  product container k111 id 171
  sync command c112 opcode 1457
  event e112 severity warning low id 457 format "e"
  telemetry t112: U32 id 457
  param p112: U32 default 112 id 457 set opcode 5914 save opcode 5915
  product record r112: U32 id 457
  product container k112 id 457
  sync command c113 opcode 1325
  event e113 severity warning low id 325 format "e"
  telemetry t113: U32 id 325
  param p113: U32 default 113 id 325 set opcode 5650 save opcode 5651
  product record r113: U32 id 325
  product container k113 id 325
  sync command c114 opcode 1127
  event e114 severity activity low id 127 format "e"
  telemetry t114: U32 id 127
  param p114: U32 default 114 id 127 set opcode 5254 save opcode 5255
  product record r114: U32 id 127
  product container k114 id 127
  sync command c115 opcode 1008
  event e115 severity diagnostic id 8 format "e"
  telemetry t115: U32 id 8
  param p115: U32 default 115 id 8 set opcode 5016 save opcode 5017
  product record r115: U32 id 8
  product container k115 id 8
  sync command c116 opcode 1147
  event e116 severity warning high id 147 format "e"
  telemetry t116: U32 id 147
  param p116: U32 default 116 id 147 set opcode 5294 save opcode 5295
  product record r116: U32 id 147
  product container k116 id 147
  sync command c117 opcode 1163
  event e117 severity command id 163 format "e"
  telemetry t117: U32 id 163
  param p117: U32 default 117 id 163 set opcode 5326 save opcode 5327
  product record r117: U32 id 163
  product container k117 id 163
  sync command c118 opcode 1232
  event e118 severity activity high id 232 format "e"
  telemetry t118: U32 id 232
  param p118: U32 default 118 id 232 set opcode 5464 save opcode 5465
  product record r118: U32 id 232
  product container k118 id 232
  sync command c119 opcode 1416
  event e119 severity diagnostic id 416 format "e"
  telemetry t119: U32 id 416
  param p119: U32 default 119 id 416 set opcode 5832 save opcode 5833
  product record r119: U32 id 416
  product container k119 id 416
  sync command c120 opcode 1379
  event e120 severity command id 379 format "e"
  telemetry t120: U32 id 379
  param p120: U32 default 120 id 379 set opcode 5758 save opcode 5759
  product record r120: U32 id 379
  product container k120 id 379
  sync command c121 opcode 1307
  event e121 severity command id 307 format "e"
  telemetry t121: U32 id 307
  param p121: U32 default 121 id 307 set opcode 5614 save opcode 5615
  product record r121: U32 id 307
  product container k121 id 307
  sync command c122 opcode 1130
  event e122 severity command id 130 format "e"
  telemetry t122: U32 id 130
  param p122: U32 default 122 id 130 set opcode 5260 save opcode 5261
  product record r122: U32 id 130
  product container k122 id 130
  sync command c123 opcode 1116
  event e123 severity activity low id 116 format "e"
  telemetry t123: U32 id 116
  param p123: U32 default 123 id 116 set opcode 5232 save opcode 5233
  product record r123: U32 id 116
  product container k123 id 116
  sync command c124 opcode 1066
  event e124 severity warning low id 66 format "e"
  telemetry t124: U32 id 66
  param p124: U32 default 124 id 66 set opcode 5132 save opcode 5133
  product record r124: U32 id 66
  product container k124 id 66
  sync command c125 opcode 1250
  event e125 severity command id 250 format "e"
  telemetry t125: U32 id 250
  param p125: U32 default 125 id 250 set opcode 5500 save opcode 5501
  product record r125: U32 id 250
  product container k125 id 250
  sync command c126 opcode 1406
  event e126 severity command id 406 format "e"
  telemetry t126: U32 id 406
  param p126: U32 default 126 id 406 set opcode 5812 save opcode 5813
  product record r126: U32 id 406
  product container k126 id 406
  sync command c127 opcode 1073
  event e127 severity warning low id 73 format "e"
  telemetry t127: U32 id 73
  param p127: U32 default 127 id 73 set opcode 5146 save opcode 5147
  product record r127: U32 id 73
  product container k127 id 73
}
instance c0: C base id 1000000 queue size 10
instance c1: C base id 2600000 queue size 10
instance c2: C base id 3200000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2 }
