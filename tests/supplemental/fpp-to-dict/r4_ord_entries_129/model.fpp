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

  sync command c0 opcode 1047
  event e0 severity warning high id 47 format "e"
  telemetry t0: U32 id 47
  param p0: U32 default 0 id 47 set opcode 5094 save opcode 5095
  product record r0: U32 id 47
  product container k0 id 47
  sync command c1 opcode 1287
  event e1 severity warning high id 287 format "e"
  telemetry t1: U32 id 287
  param p1: U32 default 1 id 287 set opcode 5574 save opcode 5575
  product record r1: U32 id 287
  product container k1 id 287
  sync command c2 opcode 1445
  event e2 severity activity low id 445 format "e"
  telemetry t2: U32 id 445
  param p2: U32 default 2 id 445 set opcode 5890 save opcode 5891
  product record r2: U32 id 445
  product container k2 id 445
  sync command c3 opcode 1220
  event e3 severity command id 220 format "e"
  telemetry t3: U32 id 220
  param p3: U32 default 3 id 220 set opcode 5440 save opcode 5441
  product record r3: U32 id 220
  product container k3 id 220
  sync command c4 opcode 1442
  event e4 severity fatal id 442 format "e"
  telemetry t4: U32 id 442
  param p4: U32 default 4 id 442 set opcode 5884 save opcode 5885
  product record r4: U32 id 442
  product container k4 id 442
  sync command c5 opcode 1166
  event e5 severity activity high id 166 format "e"
  telemetry t5: U32 id 166
  param p5: U32 default 5 id 166 set opcode 5332 save opcode 5333
  product record r5: U32 id 166
  product container k5 id 166
  sync command c6 opcode 1081
  event e6 severity activity high id 81 format "e"
  telemetry t6: U32 id 81
  param p6: U32 default 6 id 81 set opcode 5162 save opcode 5163
  product record r6: U32 id 81
  product container k6 id 81
  sync command c7 opcode 1360
  event e7 severity warning low id 360 format "e"
  telemetry t7: U32 id 360
  param p7: U32 default 7 id 360 set opcode 5720 save opcode 5721
  product record r7: U32 id 360
  product container k7 id 360
  sync command c8 opcode 1401
  event e8 severity fatal id 401 format "e"
  telemetry t8: U32 id 401
  param p8: U32 default 8 id 401 set opcode 5802 save opcode 5803
  product record r8: U32 id 401
  product container k8 id 401
  sync command c9 opcode 1202
  event e9 severity command id 202 format "e"
  telemetry t9: U32 id 202
  param p9: U32 default 9 id 202 set opcode 5404 save opcode 5405
  product record r9: U32 id 202
  product container k9 id 202
  sync command c10 opcode 1259
  event e10 severity warning low id 259 format "e"
  telemetry t10: U32 id 259
  param p10: U32 default 10 id 259 set opcode 5518 save opcode 5519
  product record r10: U32 id 259
  product container k10 id 259
  sync command c11 opcode 1126
  event e11 severity activity high id 126 format "e"
  telemetry t11: U32 id 126
  param p11: U32 default 11 id 126 set opcode 5252 save opcode 5253
  product record r11: U32 id 126
  product container k11 id 126
  sync command c12 opcode 1296
  event e12 severity fatal id 296 format "e"
  telemetry t12: U32 id 296
  param p12: U32 default 12 id 296 set opcode 5592 save opcode 5593
  product record r12: U32 id 296
  product container k12 id 296
  sync command c13 opcode 1476
  event e13 severity activity low id 476 format "e"
  telemetry t13: U32 id 476
  param p13: U32 default 13 id 476 set opcode 5952 save opcode 5953
  product record r13: U32 id 476
  product container k13 id 476
  sync command c14 opcode 1217
  event e14 severity warning low id 217 format "e"
  telemetry t14: U32 id 217
  param p14: U32 default 14 id 217 set opcode 5434 save opcode 5435
  product record r14: U32 id 217
  product container k14 id 217
  sync command c15 opcode 1470
  event e15 severity fatal id 470 format "e"
  telemetry t15: U32 id 470
  param p15: U32 default 15 id 470 set opcode 5940 save opcode 5941
  product record r15: U32 id 470
  product container k15 id 470
  sync command c16 opcode 1410
  event e16 severity command id 410 format "e"
  telemetry t16: U32 id 410
  param p16: U32 default 16 id 410 set opcode 5820 save opcode 5821
  product record r16: U32 id 410
  product container k16 id 410
  sync command c17 opcode 1358
  event e17 severity command id 358 format "e"
  telemetry t17: U32 id 358
  param p17: U32 default 17 id 358 set opcode 5716 save opcode 5717
  product record r17: U32 id 358
  product container k17 id 358
  sync command c18 opcode 1160
  event e18 severity warning low id 160 format "e"
  telemetry t18: U32 id 160
  param p18: U32 default 18 id 160 set opcode 5320 save opcode 5321
  product record r18: U32 id 160
  product container k18 id 160
  sync command c19 opcode 1458
  event e19 severity activity high id 458 format "e"
  telemetry t19: U32 id 458
  param p19: U32 default 19 id 458 set opcode 5916 save opcode 5917
  product record r19: U32 id 458
  product container k19 id 458
  sync command c20 opcode 1046
  event e20 severity fatal id 46 format "e"
  telemetry t20: U32 id 46
  param p20: U32 default 20 id 46 set opcode 5092 save opcode 5093
  product record r20: U32 id 46
  product container k20 id 46
  sync command c21 opcode 1327
  event e21 severity warning low id 327 format "e"
  telemetry t21: U32 id 327
  param p21: U32 default 21 id 327 set opcode 5654 save opcode 5655
  product record r21: U32 id 327
  product container k21 id 327
  sync command c22 opcode 1422
  event e22 severity diagnostic id 422 format "e"
  telemetry t22: U32 id 422
  param p22: U32 default 22 id 422 set opcode 5844 save opcode 5845
  product record r22: U32 id 422
  product container k22 id 422
  sync command c23 opcode 1114
  event e23 severity activity high id 114 format "e"
  telemetry t23: U32 id 114
  param p23: U32 default 23 id 114 set opcode 5228 save opcode 5229
  product record r23: U32 id 114
  product container k23 id 114
  sync command c24 opcode 1456
  event e24 severity command id 456 format "e"
  telemetry t24: U32 id 456
  param p24: U32 default 24 id 456 set opcode 5912 save opcode 5913
  product record r24: U32 id 456
  product container k24 id 456
  sync command c25 opcode 1043
  event e25 severity activity high id 43 format "e"
  telemetry t25: U32 id 43
  param p25: U32 default 25 id 43 set opcode 5086 save opcode 5087
  product record r25: U32 id 43
  product container k25 id 43
  sync command c26 opcode 1230
  event e26 severity warning low id 230 format "e"
  telemetry t26: U32 id 230
  param p26: U32 default 26 id 230 set opcode 5460 save opcode 5461
  product record r26: U32 id 230
  product container k26 id 230
  sync command c27 opcode 1204
  event e27 severity activity low id 204 format "e"
  telemetry t27: U32 id 204
  param p27: U32 default 27 id 204 set opcode 5408 save opcode 5409
  product record r27: U32 id 204
  product container k27 id 204
  sync command c28 opcode 1381
  event e28 severity fatal id 381 format "e"
  telemetry t28: U32 id 381
  param p28: U32 default 28 id 381 set opcode 5762 save opcode 5763
  product record r28: U32 id 381
  product container k28 id 381
  sync command c29 opcode 1453
  event e29 severity activity low id 453 format "e"
  telemetry t29: U32 id 453
  param p29: U32 default 29 id 453 set opcode 5906 save opcode 5907
  product record r29: U32 id 453
  product container k29 id 453
  sync command c30 opcode 1411
  event e30 severity activity high id 411 format "e"
  telemetry t30: U32 id 411
  param p30: U32 default 30 id 411 set opcode 5822 save opcode 5823
  product record r30: U32 id 411
  product container k30 id 411
  sync command c31 opcode 1200
  event e31 severity warning high id 200 format "e"
  telemetry t31: U32 id 200
  param p31: U32 default 31 id 200 set opcode 5400 save opcode 5401
  product record r31: U32 id 200
  product container k31 id 200
  sync command c32 opcode 1303
  event e32 severity fatal id 303 format "e"
  telemetry t32: U32 id 303
  param p32: U32 default 32 id 303 set opcode 5606 save opcode 5607
  product record r32: U32 id 303
  product container k32 id 303
  sync command c33 opcode 1447
  event e33 severity command id 447 format "e"
  telemetry t33: U32 id 447
  param p33: U32 default 33 id 447 set opcode 5894 save opcode 5895
  product record r33: U32 id 447
  product container k33 id 447
  sync command c34 opcode 1010
  event e34 severity warning high id 10 format "e"
  telemetry t34: U32 id 10
  param p34: U32 default 34 id 10 set opcode 5020 save opcode 5021
  product record r34: U32 id 10
  product container k34 id 10
  sync command c35 opcode 1125
  event e35 severity diagnostic id 125 format "e"
  telemetry t35: U32 id 125
  param p35: U32 default 35 id 125 set opcode 5250 save opcode 5251
  product record r35: U32 id 125
  product container k35 id 125
  sync command c36 opcode 1334
  event e36 severity activity high id 334 format "e"
  telemetry t36: U32 id 334
  param p36: U32 default 36 id 334 set opcode 5668 save opcode 5669
  product record r36: U32 id 334
  product container k36 id 334
  sync command c37 opcode 1099
  event e37 severity command id 99 format "e"
  telemetry t37: U32 id 99
  param p37: U32 default 37 id 99 set opcode 5198 save opcode 5199
  product record r37: U32 id 99
  product container k37 id 99
  sync command c38 opcode 1400
  event e38 severity diagnostic id 400 format "e"
  telemetry t38: U32 id 400
  param p38: U32 default 38 id 400 set opcode 5800 save opcode 5801
  product record r38: U32 id 400
  product container k38 id 400
  sync command c39 opcode 1270
  event e39 severity diagnostic id 270 format "e"
  telemetry t39: U32 id 270
  param p39: U32 default 39 id 270 set opcode 5540 save opcode 5541
  product record r39: U32 id 270
  product container k39 id 270
  sync command c40 opcode 1018
  event e40 severity activity high id 18 format "e"
  telemetry t40: U32 id 18
  param p40: U32 default 40 id 18 set opcode 5036 save opcode 5037
  product record r40: U32 id 18
  product container k40 id 18
  sync command c41 opcode 1163
  event e41 severity fatal id 163 format "e"
  telemetry t41: U32 id 163
  param p41: U32 default 41 id 163 set opcode 5326 save opcode 5327
  product record r41: U32 id 163
  product container k41 id 163
  sync command c42 opcode 1371
  event e42 severity activity low id 371 format "e"
  telemetry t42: U32 id 371
  param p42: U32 default 42 id 371 set opcode 5742 save opcode 5743
  product record r42: U32 id 371
  product container k42 id 371
  sync command c43 opcode 1092
  event e43 severity activity low id 92 format "e"
  telemetry t43: U32 id 92
  param p43: U32 default 43 id 92 set opcode 5184 save opcode 5185
  product record r43: U32 id 92
  product container k43 id 92
  sync command c44 opcode 1269
  event e44 severity activity low id 269 format "e"
  telemetry t44: U32 id 269
  param p44: U32 default 44 id 269 set opcode 5538 save opcode 5539
  product record r44: U32 id 269
  product container k44 id 269
  sync command c45 opcode 1361
  event e45 severity warning low id 361 format "e"
  telemetry t45: U32 id 361
  param p45: U32 default 45 id 361 set opcode 5722 save opcode 5723
  product record r45: U32 id 361
  product container k45 id 361
  sync command c46 opcode 1135
  event e46 severity warning low id 135 format "e"
  telemetry t46: U32 id 135
  param p46: U32 default 46 id 135 set opcode 5270 save opcode 5271
  product record r46: U32 id 135
  product container k46 id 135
  sync command c47 opcode 1199
  event e47 severity warning high id 199 format "e"
  telemetry t47: U32 id 199
  param p47: U32 default 47 id 199 set opcode 5398 save opcode 5399
  product record r47: U32 id 199
  product container k47 id 199
  sync command c48 opcode 1118
  event e48 severity warning high id 118 format "e"
  telemetry t48: U32 id 118
  param p48: U32 default 48 id 118 set opcode 5236 save opcode 5237
  product record r48: U32 id 118
  product container k48 id 118
  sync command c49 opcode 1379
  event e49 severity activity high id 379 format "e"
  telemetry t49: U32 id 379
  param p49: U32 default 49 id 379 set opcode 5758 save opcode 5759
  product record r49: U32 id 379
  product container k49 id 379
  sync command c50 opcode 1286
  event e50 severity fatal id 286 format "e"
  telemetry t50: U32 id 286
  param p50: U32 default 50 id 286 set opcode 5572 save opcode 5573
  product record r50: U32 id 286
  product container k50 id 286
  sync command c51 opcode 1319
  event e51 severity activity low id 319 format "e"
  telemetry t51: U32 id 319
  param p51: U32 default 51 id 319 set opcode 5638 save opcode 5639
  product record r51: U32 id 319
  product container k51 id 319
  sync command c52 opcode 1247
  event e52 severity activity low id 247 format "e"
  telemetry t52: U32 id 247
  param p52: U32 default 52 id 247 set opcode 5494 save opcode 5495
  product record r52: U32 id 247
  product container k52 id 247
  sync command c53 opcode 1508
  event e53 severity warning high id 508 format "e"
  telemetry t53: U32 id 508
  param p53: U32 default 53 id 508 set opcode 6016 save opcode 6017
  product record r53: U32 id 508
  product container k53 id 508
  sync command c54 opcode 1355
  event e54 severity activity high id 355 format "e"
  telemetry t54: U32 id 355
  param p54: U32 default 54 id 355 set opcode 5710 save opcode 5711
  product record r54: U32 id 355
  product container k54 id 355
  sync command c55 opcode 1234
  event e55 severity activity high id 234 format "e"
  telemetry t55: U32 id 234
  param p55: U32 default 55 id 234 set opcode 5468 save opcode 5469
  product record r55: U32 id 234
  product container k55 id 234
  sync command c56 opcode 1008
  event e56 severity fatal id 8 format "e"
  telemetry t56: U32 id 8
  param p56: U32 default 56 id 8 set opcode 5016 save opcode 5017
  product record r56: U32 id 8
  product container k56 id 8
  sync command c57 opcode 1484
  event e57 severity activity low id 484 format "e"
  telemetry t57: U32 id 484
  param p57: U32 default 57 id 484 set opcode 5968 save opcode 5969
  product record r57: U32 id 484
  product container k57 id 484
  sync command c58 opcode 1351
  event e58 severity diagnostic id 351 format "e"
  telemetry t58: U32 id 351
  param p58: U32 default 58 id 351 set opcode 5702 save opcode 5703
  product record r58: U32 id 351
  product container k58 id 351
  sync command c59 opcode 1095
  event e59 severity diagnostic id 95 format "e"
  telemetry t59: U32 id 95
  param p59: U32 default 59 id 95 set opcode 5190 save opcode 5191
  product record r59: U32 id 95
  product container k59 id 95
  sync command c60 opcode 1172
  event e60 severity diagnostic id 172 format "e"
  telemetry t60: U32 id 172
  param p60: U32 default 60 id 172 set opcode 5344 save opcode 5345
  product record r60: U32 id 172
  product container k60 id 172
  sync command c61 opcode 1025
  event e61 severity warning high id 25 format "e"
  telemetry t61: U32 id 25
  param p61: U32 default 61 id 25 set opcode 5050 save opcode 5051
  product record r61: U32 id 25
  product container k61 id 25
  sync command c62 opcode 1235
  event e62 severity activity high id 235 format "e"
  telemetry t62: U32 id 235
  param p62: U32 default 62 id 235 set opcode 5470 save opcode 5471
  product record r62: U32 id 235
  product container k62 id 235
  sync command c63 opcode 1027
  event e63 severity warning high id 27 format "e"
  telemetry t63: U32 id 27
  param p63: U32 default 63 id 27 set opcode 5054 save opcode 5055
  product record r63: U32 id 27
  product container k63 id 27
  sync command c64 opcode 1071
  event e64 severity activity low id 71 format "e"
  telemetry t64: U32 id 71
  param p64: U32 default 64 id 71 set opcode 5142 save opcode 5143
  product record r64: U32 id 71
  product container k64 id 71
  sync command c65 opcode 1465
  event e65 severity command id 465 format "e"
  telemetry t65: U32 id 465
  param p65: U32 default 65 id 465 set opcode 5930 save opcode 5931
  product record r65: U32 id 465
  product container k65 id 465
  sync command c66 opcode 1331
  event e66 severity fatal id 331 format "e"
  telemetry t66: U32 id 331
  param p66: U32 default 66 id 331 set opcode 5662 save opcode 5663
  product record r66: U32 id 331
  product container k66 id 331
  sync command c67 opcode 1421
  event e67 severity warning high id 421 format "e"
  telemetry t67: U32 id 421
  param p67: U32 default 67 id 421 set opcode 5842 save opcode 5843
  product record r67: U32 id 421
  product container k67 id 421
  sync command c68 opcode 1210
  event e68 severity warning low id 210 format "e"
  telemetry t68: U32 id 210
  param p68: U32 default 68 id 210 set opcode 5420 save opcode 5421
  product record r68: U32 id 210
  product container k68 id 210
  sync command c69 opcode 1121
  event e69 severity fatal id 121 format "e"
  telemetry t69: U32 id 121
  param p69: U32 default 69 id 121 set opcode 5242 save opcode 5243
  product record r69: U32 id 121
  product container k69 id 121
  sync command c70 opcode 1182
  event e70 severity activity low id 182 format "e"
  telemetry t70: U32 id 182
  param p70: U32 default 70 id 182 set opcode 5364 save opcode 5365
  product record r70: U32 id 182
  product container k70 id 182
  sync command c71 opcode 1058
  event e71 severity activity low id 58 format "e"
  telemetry t71: U32 id 58
  param p71: U32 default 71 id 58 set opcode 5116 save opcode 5117
  product record r71: U32 id 58
  product container k71 id 58
  sync command c72 opcode 1338
  event e72 severity warning low id 338 format "e"
  telemetry t72: U32 id 338
  param p72: U32 default 72 id 338 set opcode 5676 save opcode 5677
  product record r72: U32 id 338
  product container k72 id 338
  sync command c73 opcode 1159
  event e73 severity activity high id 159 format "e"
  telemetry t73: U32 id 159
  param p73: U32 default 73 id 159 set opcode 5318 save opcode 5319
  product record r73: U32 id 159
  product container k73 id 159
  sync command c74 opcode 1363
  event e74 severity command id 363 format "e"
  telemetry t74: U32 id 363
  param p74: U32 default 74 id 363 set opcode 5726 save opcode 5727
  product record r74: U32 id 363
  product container k74 id 363
  sync command c75 opcode 1522
  event e75 severity warning high id 522 format "e"
  telemetry t75: U32 id 522
  param p75: U32 default 75 id 522 set opcode 6044 save opcode 6045
  product record r75: U32 id 522
  product container k75 id 522
  sync command c76 opcode 1084
  event e76 severity activity high id 84 format "e"
  telemetry t76: U32 id 84
  param p76: U32 default 76 id 84 set opcode 5168 save opcode 5169
  product record r76: U32 id 84
  product container k76 id 84
  sync command c77 opcode 1169
  event e77 severity warning high id 169 format "e"
  telemetry t77: U32 id 169
  param p77: U32 default 77 id 169 set opcode 5338 save opcode 5339
  product record r77: U32 id 169
  product container k77 id 169
  sync command c78 opcode 1429
  event e78 severity fatal id 429 format "e"
  telemetry t78: U32 id 429
  param p78: U32 default 78 id 429 set opcode 5858 save opcode 5859
  product record r78: U32 id 429
  product container k78 id 429
  sync command c79 opcode 1112
  event e79 severity warning high id 112 format "e"
  telemetry t79: U32 id 112
  param p79: U32 default 79 id 112 set opcode 5224 save opcode 5225
  product record r79: U32 id 112
  product container k79 id 112
  sync command c80 opcode 1087
  event e80 severity command id 87 format "e"
  telemetry t80: U32 id 87
  param p80: U32 default 80 id 87 set opcode 5174 save opcode 5175
  product record r80: U32 id 87
  product container k80 id 87
  sync command c81 opcode 1298
  event e81 severity activity high id 298 format "e"
  telemetry t81: U32 id 298
  param p81: U32 default 81 id 298 set opcode 5596 save opcode 5597
  product record r81: U32 id 298
  product container k81 id 298
  sync command c82 opcode 1236
  event e82 severity fatal id 236 format "e"
  telemetry t82: U32 id 236
  param p82: U32 default 82 id 236 set opcode 5472 save opcode 5473
  product record r82: U32 id 236
  product container k82 id 236
  sync command c83 opcode 1156
  event e83 severity warning high id 156 format "e"
  telemetry t83: U32 id 156
  param p83: U32 default 83 id 156 set opcode 5312 save opcode 5313
  product record r83: U32 id 156
  product container k83 id 156
  sync command c84 opcode 1275
  event e84 severity fatal id 275 format "e"
  telemetry t84: U32 id 275
  param p84: U32 default 84 id 275 set opcode 5550 save opcode 5551
  product record r84: U32 id 275
  product container k84 id 275
  sync command c85 opcode 1428
  event e85 severity warning high id 428 format "e"
  telemetry t85: U32 id 428
  param p85: U32 default 85 id 428 set opcode 5856 save opcode 5857
  product record r85: U32 id 428
  product container k85 id 428
  sync command c86 opcode 1250
  event e86 severity activity low id 250 format "e"
  telemetry t86: U32 id 250
  param p86: U32 default 86 id 250 set opcode 5500 save opcode 5501
  product record r86: U32 id 250
  product container k86 id 250
  sync command c87 opcode 1441
  event e87 severity warning low id 441 format "e"
  telemetry t87: U32 id 441
  param p87: U32 default 87 id 441 set opcode 5882 save opcode 5883
  product record r87: U32 id 441
  product container k87 id 441
  sync command c88 opcode 1505
  event e88 severity warning high id 505 format "e"
  telemetry t88: U32 id 505
  param p88: U32 default 88 id 505 set opcode 6010 save opcode 6011
  product record r88: U32 id 505
  product container k88 id 505
  sync command c89 opcode 1504
  event e89 severity fatal id 504 format "e"
  telemetry t89: U32 id 504
  param p89: U32 default 89 id 504 set opcode 6008 save opcode 6009
  product record r89: U32 id 504
  product container k89 id 504
  sync command c90 opcode 1306
  event e90 severity activity low id 306 format "e"
  telemetry t90: U32 id 306
  param p90: U32 default 90 id 306 set opcode 5612 save opcode 5613
  product record r90: U32 id 306
  product container k90 id 306
  sync command c91 opcode 1107
  event e91 severity diagnostic id 107 format "e"
  telemetry t91: U32 id 107
  param p91: U32 default 91 id 107 set opcode 5214 save opcode 5215
  product record r91: U32 id 107
  product container k91 id 107
  sync command c92 opcode 1404
  event e92 severity warning low id 404 format "e"
  telemetry t92: U32 id 404
  param p92: U32 default 92 id 404 set opcode 5808 save opcode 5809
  product record r92: U32 id 404
  product container k92 id 404
  sync command c93 opcode 1350
  event e93 severity warning low id 350 format "e"
  telemetry t93: U32 id 350
  param p93: U32 default 93 id 350 set opcode 5700 save opcode 5701
  product record r93: U32 id 350
  product container k93 id 350
  sync command c94 opcode 1183
  event e94 severity diagnostic id 183 format "e"
  telemetry t94: U32 id 183
  param p94: U32 default 94 id 183 set opcode 5366 save opcode 5367
  product record r94: U32 id 183
  product container k94 id 183
  sync command c95 opcode 1212
  event e95 severity warning high id 212 format "e"
  telemetry t95: U32 id 212
  param p95: U32 default 95 id 212 set opcode 5424 save opcode 5425
  product record r95: U32 id 212
  product container k95 id 212
  sync command c96 opcode 1273
  event e96 severity diagnostic id 273 format "e"
  telemetry t96: U32 id 273
  param p96: U32 default 96 id 273 set opcode 5546 save opcode 5547
  product record r96: U32 id 273
  product container k96 id 273
  sync command c97 opcode 1165
  event e97 severity warning high id 165 format "e"
  telemetry t97: U32 id 165
  param p97: U32 default 97 id 165 set opcode 5330 save opcode 5331
  product record r97: U32 id 165
  product container k97 id 165
  sync command c98 opcode 1340
  event e98 severity diagnostic id 340 format "e"
  telemetry t98: U32 id 340
  param p98: U32 default 98 id 340 set opcode 5680 save opcode 5681
  product record r98: U32 id 340
  product container k98 id 340
  sync command c99 opcode 1123
  event e99 severity fatal id 123 format "e"
  telemetry t99: U32 id 123
  param p99: U32 default 99 id 123 set opcode 5246 save opcode 5247
  product record r99: U32 id 123
  product container k99 id 123
  sync command c100 opcode 1168
  event e100 severity warning high id 168 format "e"
  telemetry t100: U32 id 168
  param p100: U32 default 100 id 168 set opcode 5336 save opcode 5337
  product record r100: U32 id 168
  product container k100 id 168
  sync command c101 opcode 1357
  event e101 severity fatal id 357 format "e"
  telemetry t101: U32 id 357
  param p101: U32 default 101 id 357 set opcode 5714 save opcode 5715
  product record r101: U32 id 357
  product container k101 id 357
  sync command c102 opcode 1444
  event e102 severity warning high id 444 format "e"
  telemetry t102: U32 id 444
  param p102: U32 default 102 id 444 set opcode 5888 save opcode 5889
  product record r102: U32 id 444
  product container k102 id 444
  sync command c103 opcode 1189
  event e103 severity activity low id 189 format "e"
  telemetry t103: U32 id 189
  param p103: U32 default 103 id 189 set opcode 5378 save opcode 5379
  product record r103: U32 id 189
  product container k103 id 189
  sync command c104 opcode 1419
  event e104 severity activity high id 419 format "e"
  telemetry t104: U32 id 419
  param p104: U32 default 104 id 419 set opcode 5838 save opcode 5839
  product record r104: U32 id 419
  product container k104 id 419
  sync command c105 opcode 1471
  event e105 severity fatal id 471 format "e"
  telemetry t105: U32 id 471
  param p105: U32 default 105 id 471 set opcode 5942 save opcode 5943
  product record r105: U32 id 471
  product container k105 id 471
  sync command c106 opcode 1106
  event e106 severity command id 106 format "e"
  telemetry t106: U32 id 106
  param p106: U32 default 106 id 106 set opcode 5212 save opcode 5213
  product record r106: U32 id 106
  product container k106 id 106
  sync command c107 opcode 1024
  event e107 severity warning high id 24 format "e"
  telemetry t107: U32 id 24
  param p107: U32 default 107 id 24 set opcode 5048 save opcode 5049
  product record r107: U32 id 24
  product container k107 id 24
  sync command c108 opcode 1196
  event e108 severity command id 196 format "e"
  telemetry t108: U32 id 196
  param p108: U32 default 108 id 196 set opcode 5392 save opcode 5393
  product record r108: U32 id 196
  product container k108 id 196
  sync command c109 opcode 1158
  event e109 severity warning low id 158 format "e"
  telemetry t109: U32 id 158
  param p109: U32 default 109 id 158 set opcode 5316 save opcode 5317
  product record r109: U32 id 158
  product container k109 id 158
  sync command c110 opcode 1193
  event e110 severity command id 193 format "e"
  telemetry t110: U32 id 193
  param p110: U32 default 110 id 193 set opcode 5386 save opcode 5387
  product record r110: U32 id 193
  product container k110 id 193
  sync command c111 opcode 1004
  event e111 severity diagnostic id 4 format "e"
  telemetry t111: U32 id 4
  param p111: U32 default 111 id 4 set opcode 5008 save opcode 5009
  product record r111: U32 id 4
  product container k111 id 4
  sync command c112 opcode 1258
  event e112 severity activity low id 258 format "e"
  telemetry t112: U32 id 258
  param p112: U32 default 112 id 258 set opcode 5516 save opcode 5517
  product record r112: U32 id 258
  product container k112 id 258
  sync command c113 opcode 1480
  event e113 severity command id 480 format "e"
  telemetry t113: U32 id 480
  param p113: U32 default 113 id 480 set opcode 5960 save opcode 5961
  product record r113: U32 id 480
  product container k113 id 480
  sync command c114 opcode 1368
  event e114 severity fatal id 368 format "e"
  telemetry t114: U32 id 368
  param p114: U32 default 114 id 368 set opcode 5736 save opcode 5737
  product record r114: U32 id 368
  product container k114 id 368
  sync command c115 opcode 1467
  event e115 severity warning low id 467 format "e"
  telemetry t115: U32 id 467
  param p115: U32 default 115 id 467 set opcode 5934 save opcode 5935
  product record r115: U32 id 467
  product container k115 id 467
  sync command c116 opcode 1229
  event e116 severity command id 229 format "e"
  telemetry t116: U32 id 229
  param p116: U32 default 116 id 229 set opcode 5458 save opcode 5459
  product record r116: U32 id 229
  product container k116 id 229
  sync command c117 opcode 1198
  event e117 severity fatal id 198 format "e"
  telemetry t117: U32 id 198
  param p117: U32 default 117 id 198 set opcode 5396 save opcode 5397
  product record r117: U32 id 198
  product container k117 id 198
  sync command c118 opcode 1110
  event e118 severity command id 110 format "e"
  telemetry t118: U32 id 110
  param p118: U32 default 118 id 110 set opcode 5220 save opcode 5221
  product record r118: U32 id 110
  product container k118 id 110
  sync command c119 opcode 1362
  event e119 severity command id 362 format "e"
  telemetry t119: U32 id 362
  param p119: U32 default 119 id 362 set opcode 5724 save opcode 5725
  product record r119: U32 id 362
  product container k119 id 362
  sync command c120 opcode 1009
  event e120 severity command id 9 format "e"
  telemetry t120: U32 id 9
  param p120: U32 default 120 id 9 set opcode 5018 save opcode 5019
  product record r120: U32 id 9
  product container k120 id 9
  sync command c121 opcode 1082
  event e121 severity command id 82 format "e"
  telemetry t121: U32 id 82
  param p121: U32 default 121 id 82 set opcode 5164 save opcode 5165
  product record r121: U32 id 82
  product container k121 id 82
  sync command c122 opcode 1503
  event e122 severity command id 503 format "e"
  telemetry t122: U32 id 503
  param p122: U32 default 122 id 503 set opcode 6006 save opcode 6007
  product record r122: U32 id 503
  product container k122 id 503
  sync command c123 opcode 1294
  event e123 severity warning high id 294 format "e"
  telemetry t123: U32 id 294
  param p123: U32 default 123 id 294 set opcode 5588 save opcode 5589
  product record r123: U32 id 294
  product container k123 id 294
  sync command c124 opcode 1416
  event e124 severity warning high id 416 format "e"
  telemetry t124: U32 id 416
  param p124: U32 default 124 id 416 set opcode 5832 save opcode 5833
  product record r124: U32 id 416
  product container k124 id 416
  sync command c125 opcode 1033
  event e125 severity warning low id 33 format "e"
  telemetry t125: U32 id 33
  param p125: U32 default 125 id 33 set opcode 5066 save opcode 5067
  product record r125: U32 id 33
  product container k125 id 33
  sync command c126 opcode 1278
  event e126 severity warning low id 278 format "e"
  telemetry t126: U32 id 278
  param p126: U32 default 126 id 278 set opcode 5556 save opcode 5557
  product record r126: U32 id 278
  product container k126 id 278
  sync command c127 opcode 1002
  event e127 severity diagnostic id 2 format "e"
  telemetry t127: U32 id 2
  param p127: U32 default 127 id 2 set opcode 5004 save opcode 5005
  product record r127: U32 id 2
  product container k127 id 2
  sync command c128 opcode 1466
  event e128 severity warning low id 466 format "e"
  telemetry t128: U32 id 466
  param p128: U32 default 128 id 466 set opcode 5932 save opcode 5933
  product record r128: U32 id 466
  product container k128 id 466
}
instance c0: C base id 400000 queue size 10
instance c1: C base id 3500000 queue size 10
instance c2: C base id 1900000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2 }
