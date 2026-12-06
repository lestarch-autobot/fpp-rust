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

  sync command c0 opcode 1198
  event e0 severity warning high id 198 format "e"
  telemetry t0: U32 id 198
  param p0: U32 default 0 id 198 set opcode 5396 save opcode 5397
  product record r0: U32 id 198
  product container k0 id 198
  sync command c1 opcode 1195
  event e1 severity command id 195 format "e"
  telemetry t1: U32 id 195
  param p1: U32 default 1 id 195 set opcode 5390 save opcode 5391
  product record r1: U32 id 195
  product container k1 id 195
  sync command c2 opcode 1113
  event e2 severity command id 113 format "e"
  telemetry t2: U32 id 113
  param p2: U32 default 2 id 113 set opcode 5226 save opcode 5227
  product record r2: U32 id 113
  product container k2 id 113
  sync command c3 opcode 1010
  event e3 severity warning low id 10 format "e"
  telemetry t3: U32 id 10
  param p3: U32 default 3 id 10 set opcode 5020 save opcode 5021
  product record r3: U32 id 10
  product container k3 id 10
  sync command c4 opcode 1058
  event e4 severity diagnostic id 58 format "e"
  telemetry t4: U32 id 58
  param p4: U32 default 4 id 58 set opcode 5116 save opcode 5117
  product record r4: U32 id 58
  product container k4 id 58
  sync command c5 opcode 1038
  event e5 severity command id 38 format "e"
  telemetry t5: U32 id 38
  param p5: U32 default 5 id 38 set opcode 5076 save opcode 5077
  product record r5: U32 id 38
  product container k5 id 38
  sync command c6 opcode 1114
  event e6 severity fatal id 114 format "e"
  telemetry t6: U32 id 114
  param p6: U32 default 6 id 114 set opcode 5228 save opcode 5229
  product record r6: U32 id 114
  product container k6 id 114
  sync command c7 opcode 1343
  event e7 severity warning high id 343 format "e"
  telemetry t7: U32 id 343
  param p7: U32 default 7 id 343 set opcode 5686 save opcode 5687
  product record r7: U32 id 343
  product container k7 id 343
  sync command c8 opcode 1194
  event e8 severity fatal id 194 format "e"
  telemetry t8: U32 id 194
  param p8: U32 default 8 id 194 set opcode 5388 save opcode 5389
  product record r8: U32 id 194
  product container k8 id 194
  sync command c9 opcode 1136
  event e9 severity command id 136 format "e"
  telemetry t9: U32 id 136
  param p9: U32 default 9 id 136 set opcode 5272 save opcode 5273
  product record r9: U32 id 136
  product container k9 id 136
  sync command c10 opcode 1158
  event e10 severity fatal id 158 format "e"
  telemetry t10: U32 id 158
  param p10: U32 default 10 id 158 set opcode 5316 save opcode 5317
  product record r10: U32 id 158
  product container k10 id 158
  sync command c11 opcode 1265
  event e11 severity command id 265 format "e"
  telemetry t11: U32 id 265
  param p11: U32 default 11 id 265 set opcode 5530 save opcode 5531
  product record r11: U32 id 265
  product container k11 id 265
  sync command c12 opcode 1379
  event e12 severity activity high id 379 format "e"
  telemetry t12: U32 id 379
  param p12: U32 default 12 id 379 set opcode 5758 save opcode 5759
  product record r12: U32 id 379
  product container k12 id 379
  sync command c13 opcode 1083
  event e13 severity warning low id 83 format "e"
  telemetry t13: U32 id 83
  param p13: U32 default 13 id 83 set opcode 5166 save opcode 5167
  product record r13: U32 id 83
  product container k13 id 83
  sync command c14 opcode 1315
  event e14 severity diagnostic id 315 format "e"
  telemetry t14: U32 id 315
  param p14: U32 default 14 id 315 set opcode 5630 save opcode 5631
  product record r14: U32 id 315
  product container k14 id 315
  sync command c15 opcode 1244
  event e15 severity fatal id 244 format "e"
  telemetry t15: U32 id 244
  param p15: U32 default 15 id 244 set opcode 5488 save opcode 5489
  product record r15: U32 id 244
  product container k15 id 244
  sync command c16 opcode 1314
  event e16 severity diagnostic id 314 format "e"
  telemetry t16: U32 id 314
  param p16: U32 default 16 id 314 set opcode 5628 save opcode 5629
  product record r16: U32 id 314
  product container k16 id 314
  sync command c17 opcode 1385
  event e17 severity fatal id 385 format "e"
  telemetry t17: U32 id 385
  param p17: U32 default 17 id 385 set opcode 5770 save opcode 5771
  product record r17: U32 id 385
  product container k17 id 385
  sync command c18 opcode 1283
  event e18 severity diagnostic id 283 format "e"
  telemetry t18: U32 id 283
  param p18: U32 default 18 id 283 set opcode 5566 save opcode 5567
  product record r18: U32 id 283
  product container k18 id 283
  sync command c19 opcode 1187
  event e19 severity diagnostic id 187 format "e"
  telemetry t19: U32 id 187
  param p19: U32 default 19 id 187 set opcode 5374 save opcode 5375
  product record r19: U32 id 187
  product container k19 id 187
  sync command c20 opcode 1341
  event e20 severity warning low id 341 format "e"
  telemetry t20: U32 id 341
  param p20: U32 default 20 id 341 set opcode 5682 save opcode 5683
  product record r20: U32 id 341
  product container k20 id 341
  sync command c21 opcode 1178
  event e21 severity command id 178 format "e"
  telemetry t21: U32 id 178
  param p21: U32 default 21 id 178 set opcode 5356 save opcode 5357
  product record r21: U32 id 178
  product container k21 id 178
  sync command c22 opcode 1179
  event e22 severity fatal id 179 format "e"
  telemetry t22: U32 id 179
  param p22: U32 default 22 id 179 set opcode 5358 save opcode 5359
  product record r22: U32 id 179
  product container k22 id 179
  sync command c23 opcode 1208
  event e23 severity diagnostic id 208 format "e"
  telemetry t23: U32 id 208
  param p23: U32 default 23 id 208 set opcode 5416 save opcode 5417
  product record r23: U32 id 208
  product container k23 id 208
  sync command c24 opcode 1142
  event e24 severity warning high id 142 format "e"
  telemetry t24: U32 id 142
  param p24: U32 default 24 id 142 set opcode 5284 save opcode 5285
  product record r24: U32 id 142
  product container k24 id 142
  sync command c25 opcode 1037
  event e25 severity warning high id 37 format "e"
  telemetry t25: U32 id 37
  param p25: U32 default 25 id 37 set opcode 5074 save opcode 5075
  product record r25: U32 id 37
  product container k25 id 37
  sync command c26 opcode 1216
  event e26 severity activity high id 216 format "e"
  telemetry t26: U32 id 216
  param p26: U32 default 26 id 216 set opcode 5432 save opcode 5433
  product record r26: U32 id 216
  product container k26 id 216
  sync command c27 opcode 1118
  event e27 severity warning high id 118 format "e"
  telemetry t27: U32 id 118
  param p27: U32 default 27 id 118 set opcode 5236 save opcode 5237
  product record r27: U32 id 118
  product container k27 id 118
  sync command c28 opcode 1407
  event e28 severity fatal id 407 format "e"
  telemetry t28: U32 id 407
  param p28: U32 default 28 id 407 set opcode 5814 save opcode 5815
  product record r28: U32 id 407
  product container k28 id 407
  sync command c29 opcode 1000
  event e29 severity diagnostic id 0 format "e"
  telemetry t29: U32 id 0
  param p29: U32 default 29 id 0 set opcode 5000 save opcode 5001
  product record r29: U32 id 0
  product container k29 id 0
  sync command c30 opcode 1148
  event e30 severity warning high id 148 format "e"
  telemetry t30: U32 id 148
  param p30: U32 default 30 id 148 set opcode 5296 save opcode 5297
  product record r30: U32 id 148
  product container k30 id 148
  sync command c31 opcode 1277
  event e31 severity activity low id 277 format "e"
  telemetry t31: U32 id 277
  param p31: U32 default 31 id 277 set opcode 5554 save opcode 5555
  product record r31: U32 id 277
  product container k31 id 277
  sync command c32 opcode 1017
  event e32 severity command id 17 format "e"
  telemetry t32: U32 id 17
  param p32: U32 default 32 id 17 set opcode 5034 save opcode 5035
  product record r32: U32 id 17
  product container k32 id 17
  sync command c33 opcode 1325
  event e33 severity fatal id 325 format "e"
  telemetry t33: U32 id 325
  param p33: U32 default 33 id 325 set opcode 5650 save opcode 5651
  product record r33: U32 id 325
  product container k33 id 325
  sync command c34 opcode 1190
  event e34 severity command id 190 format "e"
  telemetry t34: U32 id 190
  param p34: U32 default 34 id 190 set opcode 5380 save opcode 5381
  product record r34: U32 id 190
  product container k34 id 190
  sync command c35 opcode 1363
  event e35 severity command id 363 format "e"
  telemetry t35: U32 id 363
  param p35: U32 default 35 id 363 set opcode 5726 save opcode 5727
  product record r35: U32 id 363
  product container k35 id 363
  sync command c36 opcode 1336
  event e36 severity command id 336 format "e"
  telemetry t36: U32 id 336
  param p36: U32 default 36 id 336 set opcode 5672 save opcode 5673
  product record r36: U32 id 336
  product container k36 id 336
  sync command c37 opcode 1344
  event e37 severity diagnostic id 344 format "e"
  telemetry t37: U32 id 344
  param p37: U32 default 37 id 344 set opcode 5688 save opcode 5689
  product record r37: U32 id 344
  product container k37 id 344
  sync command c38 opcode 1245
  event e38 severity activity high id 245 format "e"
  telemetry t38: U32 id 245
  param p38: U32 default 38 id 245 set opcode 5490 save opcode 5491
  product record r38: U32 id 245
  product container k38 id 245
  sync command c39 opcode 1210
  event e39 severity fatal id 210 format "e"
  telemetry t39: U32 id 210
  param p39: U32 default 39 id 210 set opcode 5420 save opcode 5421
  product record r39: U32 id 210
  product container k39 id 210
  sync command c40 opcode 1130
  event e40 severity activity low id 130 format "e"
  telemetry t40: U32 id 130
  param p40: U32 default 40 id 130 set opcode 5260 save opcode 5261
  product record r40: U32 id 130
  product container k40 id 130
  sync command c41 opcode 1224
  event e41 severity warning low id 224 format "e"
  telemetry t41: U32 id 224
  param p41: U32 default 41 id 224 set opcode 5448 save opcode 5449
  product record r41: U32 id 224
  product container k41 id 224
  sync command c42 opcode 1070
  event e42 severity warning high id 70 format "e"
  telemetry t42: U32 id 70
  param p42: U32 default 42 id 70 set opcode 5140 save opcode 5141
  product record r42: U32 id 70
  product container k42 id 70
  sync command c43 opcode 1359
  event e43 severity activity low id 359 format "e"
  telemetry t43: U32 id 359
  param p43: U32 default 43 id 359 set opcode 5718 save opcode 5719
  product record r43: U32 id 359
  product container k43 id 359
  sync command c44 opcode 1253
  event e44 severity warning high id 253 format "e"
  telemetry t44: U32 id 253
  param p44: U32 default 44 id 253 set opcode 5506 save opcode 5507
  product record r44: U32 id 253
  product container k44 id 253
  sync command c45 opcode 1319
  event e45 severity activity high id 319 format "e"
  telemetry t45: U32 id 319
  param p45: U32 default 45 id 319 set opcode 5638 save opcode 5639
  product record r45: U32 id 319
  product container k45 id 319
  sync command c46 opcode 1304
  event e46 severity activity high id 304 format "e"
  telemetry t46: U32 id 304
  param p46: U32 default 46 id 304 set opcode 5608 save opcode 5609
  product record r46: U32 id 304
  product container k46 id 304
  sync command c47 opcode 1183
  event e47 severity diagnostic id 183 format "e"
  telemetry t47: U32 id 183
  param p47: U32 default 47 id 183 set opcode 5366 save opcode 5367
  product record r47: U32 id 183
  product container k47 id 183
  sync command c48 opcode 1149
  event e48 severity activity low id 149 format "e"
  telemetry t48: U32 id 149
  param p48: U32 default 48 id 149 set opcode 5298 save opcode 5299
  product record r48: U32 id 149
  product container k48 id 149
  sync command c49 opcode 1005
  event e49 severity activity low id 5 format "e"
  telemetry t49: U32 id 5
  param p49: U32 default 49 id 5 set opcode 5010 save opcode 5011
  product record r49: U32 id 5
  product container k49 id 5
  sync command c50 opcode 1039
  event e50 severity activity low id 39 format "e"
  telemetry t50: U32 id 39
  param p50: U32 default 50 id 39 set opcode 5078 save opcode 5079
  product record r50: U32 id 39
  product container k50 id 39
  sync command c51 opcode 1200
  event e51 severity activity high id 200 format "e"
  telemetry t51: U32 id 200
  param p51: U32 default 51 id 200 set opcode 5400 save opcode 5401
  product record r51: U32 id 200
  product container k51 id 200
  sync command c52 opcode 1062
  event e52 severity fatal id 62 format "e"
  telemetry t52: U32 id 62
  param p52: U32 default 52 id 62 set opcode 5124 save opcode 5125
  product record r52: U32 id 62
  product container k52 id 62
  sync command c53 opcode 1267
  event e53 severity warning high id 267 format "e"
  telemetry t53: U32 id 267
  param p53: U32 default 53 id 267 set opcode 5534 save opcode 5535
  product record r53: U32 id 267
  product container k53 id 267
  sync command c54 opcode 1204
  event e54 severity warning low id 204 format "e"
  telemetry t54: U32 id 204
  param p54: U32 default 54 id 204 set opcode 5408 save opcode 5409
  product record r54: U32 id 204
  product container k54 id 204
  sync command c55 opcode 1107
  event e55 severity fatal id 107 format "e"
  telemetry t55: U32 id 107
  param p55: U32 default 55 id 107 set opcode 5214 save opcode 5215
  product record r55: U32 id 107
  product container k55 id 107
  sync command c56 opcode 1338
  event e56 severity diagnostic id 338 format "e"
  telemetry t56: U32 id 338
  param p56: U32 default 56 id 338 set opcode 5676 save opcode 5677
  product record r56: U32 id 338
  product container k56 id 338
  sync command c57 opcode 1082
  event e57 severity diagnostic id 82 format "e"
  telemetry t57: U32 id 82
  param p57: U32 default 57 id 82 set opcode 5164 save opcode 5165
  product record r57: U32 id 82
  product container k57 id 82
  sync command c58 opcode 1138
  event e58 severity warning high id 138 format "e"
  telemetry t58: U32 id 138
  param p58: U32 default 58 id 138 set opcode 5276 save opcode 5277
  product record r58: U32 id 138
  product container k58 id 138
  sync command c59 opcode 1025
  event e59 severity warning high id 25 format "e"
  telemetry t59: U32 id 25
  param p59: U32 default 59 id 25 set opcode 5050 save opcode 5051
  product record r59: U32 id 25
  product container k59 id 25
  sync command c60 opcode 1020
  event e60 severity fatal id 20 format "e"
  telemetry t60: U32 id 20
  param p60: U32 default 60 id 20 set opcode 5040 save opcode 5041
  product record r60: U32 id 20
  product container k60 id 20
  sync command c61 opcode 1047
  event e61 severity command id 47 format "e"
  telemetry t61: U32 id 47
  param p61: U32 default 61 id 47 set opcode 5094 save opcode 5095
  product record r61: U32 id 47
  product container k61 id 47
  sync command c62 opcode 1270
  event e62 severity activity high id 270 format "e"
  telemetry t62: U32 id 270
  param p62: U32 default 62 id 270 set opcode 5540 save opcode 5541
  product record r62: U32 id 270
  product container k62 id 270
  sync command c63 opcode 1230
  event e63 severity diagnostic id 230 format "e"
  telemetry t63: U32 id 230
  param p63: U32 default 63 id 230 set opcode 5460 save opcode 5461
  product record r63: U32 id 230
  product container k63 id 230
  sync command c64 opcode 1176
  event e64 severity activity high id 176 format "e"
  telemetry t64: U32 id 176
  param p64: U32 default 64 id 176 set opcode 5352 save opcode 5353
  product record r64: U32 id 176
  product container k64 id 176
  sync command c65 opcode 1013
  event e65 severity command id 13 format "e"
  telemetry t65: U32 id 13
  param p65: U32 default 65 id 13 set opcode 5026 save opcode 5027
  product record r65: U32 id 13
  product container k65 id 13
  sync command c66 opcode 1386
  event e66 severity diagnostic id 386 format "e"
  telemetry t66: U32 id 386
  param p66: U32 default 66 id 386 set opcode 5772 save opcode 5773
  product record r66: U32 id 386
  product container k66 id 386
  sync command c67 opcode 1302
  event e67 severity warning high id 302 format "e"
  telemetry t67: U32 id 302
  param p67: U32 default 67 id 302 set opcode 5604 save opcode 5605
  product record r67: U32 id 302
  product container k67 id 302
  sync command c68 opcode 1103
  event e68 severity diagnostic id 103 format "e"
  telemetry t68: U32 id 103
  param p68: U32 default 68 id 103 set opcode 5206 save opcode 5207
  product record r68: U32 id 103
  product container k68 id 103
  sync command c69 opcode 1335
  event e69 severity diagnostic id 335 format "e"
  telemetry t69: U32 id 335
  param p69: U32 default 69 id 335 set opcode 5670 save opcode 5671
  product record r69: U32 id 335
  product container k69 id 335
  sync command c70 opcode 1169
  event e70 severity warning low id 169 format "e"
  telemetry t70: U32 id 169
  param p70: U32 default 70 id 169 set opcode 5338 save opcode 5339
  product record r70: U32 id 169
  product container k70 id 169
  sync command c71 opcode 1125
  event e71 severity fatal id 125 format "e"
  telemetry t71: U32 id 125
  param p71: U32 default 71 id 125 set opcode 5250 save opcode 5251
  product record r71: U32 id 125
  product container k71 id 125
  sync command c72 opcode 1294
  event e72 severity command id 294 format "e"
  telemetry t72: U32 id 294
  param p72: U32 default 72 id 294 set opcode 5588 save opcode 5589
  product record r72: U32 id 294
  product container k72 id 294
  sync command c73 opcode 1151
  event e73 severity fatal id 151 format "e"
  telemetry t73: U32 id 151
  param p73: U32 default 73 id 151 set opcode 5302 save opcode 5303
  product record r73: U32 id 151
  product container k73 id 151
  sync command c74 opcode 1396
  event e74 severity warning high id 396 format "e"
  telemetry t74: U32 id 396
  param p74: U32 default 74 id 396 set opcode 5792 save opcode 5793
  product record r74: U32 id 396
  product container k74 id 396
  sync command c75 opcode 1318
  event e75 severity fatal id 318 format "e"
  telemetry t75: U32 id 318
  param p75: U32 default 75 id 318 set opcode 5636 save opcode 5637
  product record r75: U32 id 318
  product container k75 id 318
  sync command c76 opcode 1146
  event e76 severity activity high id 146 format "e"
  telemetry t76: U32 id 146
  param p76: U32 default 76 id 146 set opcode 5292 save opcode 5293
  product record r76: U32 id 146
  product container k76 id 146
  sync command c77 opcode 1161
  event e77 severity fatal id 161 format "e"
  telemetry t77: U32 id 161
  param p77: U32 default 77 id 161 set opcode 5322 save opcode 5323
  product record r77: U32 id 161
  product container k77 id 161
  sync command c78 opcode 1164
  event e78 severity warning low id 164 format "e"
  telemetry t78: U32 id 164
  param p78: U32 default 78 id 164 set opcode 5328 save opcode 5329
  product record r78: U32 id 164
  product container k78 id 164
  sync command c79 opcode 1160
  event e79 severity warning high id 160 format "e"
  telemetry t79: U32 id 160
  param p79: U32 default 79 id 160 set opcode 5320 save opcode 5321
  product record r79: U32 id 160
  product container k79 id 160
  sync command c80 opcode 1135
  event e80 severity activity low id 135 format "e"
  telemetry t80: U32 id 135
  param p80: U32 default 80 id 135 set opcode 5270 save opcode 5271
  product record r80: U32 id 135
  product container k80 id 135
  sync command c81 opcode 1052
  event e81 severity activity high id 52 format "e"
  telemetry t81: U32 id 52
  param p81: U32 default 81 id 52 set opcode 5104 save opcode 5105
  product record r81: U32 id 52
  product container k81 id 52
  sync command c82 opcode 1080
  event e82 severity activity high id 80 format "e"
  telemetry t82: U32 id 80
  param p82: U32 default 82 id 80 set opcode 5160 save opcode 5161
  product record r82: U32 id 80
  product container k82 id 80
  sync command c83 opcode 1159
  event e83 severity warning high id 159 format "e"
  telemetry t83: U32 id 159
  param p83: U32 default 83 id 159 set opcode 5318 save opcode 5319
  product record r83: U32 id 159
  product container k83 id 159
  sync command c84 opcode 1226
  event e84 severity diagnostic id 226 format "e"
  telemetry t84: U32 id 226
  param p84: U32 default 84 id 226 set opcode 5452 save opcode 5453
  product record r84: U32 id 226
  product container k84 id 226
  sync command c85 opcode 1259
  event e85 severity fatal id 259 format "e"
  telemetry t85: U32 id 259
  param p85: U32 default 85 id 259 set opcode 5518 save opcode 5519
  product record r85: U32 id 259
  product container k85 id 259
  sync command c86 opcode 1119
  event e86 severity activity high id 119 format "e"
  telemetry t86: U32 id 119
  param p86: U32 default 86 id 119 set opcode 5238 save opcode 5239
  product record r86: U32 id 119
  product container k86 id 119
  sync command c87 opcode 1321
  event e87 severity warning high id 321 format "e"
  telemetry t87: U32 id 321
  param p87: U32 default 87 id 321 set opcode 5642 save opcode 5643
  product record r87: U32 id 321
  product container k87 id 321
  sync command c88 opcode 1123
  event e88 severity command id 123 format "e"
  telemetry t88: U32 id 123
  param p88: U32 default 88 id 123 set opcode 5246 save opcode 5247
  product record r88: U32 id 123
  product container k88 id 123
  sync command c89 opcode 1172
  event e89 severity activity high id 172 format "e"
  telemetry t89: U32 id 172
  param p89: U32 default 89 id 172 set opcode 5344 save opcode 5345
  product record r89: U32 id 172
  product container k89 id 172
  sync command c90 opcode 1075
  event e90 severity fatal id 75 format "e"
  telemetry t90: U32 id 75
  param p90: U32 default 90 id 75 set opcode 5150 save opcode 5151
  product record r90: U32 id 75
  product container k90 id 75
  sync command c91 opcode 1203
  event e91 severity activity high id 203 format "e"
  telemetry t91: U32 id 203
  param p91: U32 default 91 id 203 set opcode 5406 save opcode 5407
  product record r91: U32 id 203
  product container k91 id 203
  sync command c92 opcode 1241
  event e92 severity warning high id 241 format "e"
  telemetry t92: U32 id 241
  param p92: U32 default 92 id 241 set opcode 5482 save opcode 5483
  product record r92: U32 id 241
  product container k92 id 241
  sync command c93 opcode 1239
  event e93 severity fatal id 239 format "e"
  telemetry t93: U32 id 239
  param p93: U32 default 93 id 239 set opcode 5478 save opcode 5479
  product record r93: U32 id 239
  product container k93 id 239
  sync command c94 opcode 1072
  event e94 severity fatal id 72 format "e"
  telemetry t94: U32 id 72
  param p94: U32 default 94 id 72 set opcode 5144 save opcode 5145
  product record r94: U32 id 72
  product container k94 id 72
  sync command c95 opcode 1206
  event e95 severity warning high id 206 format "e"
  telemetry t95: U32 id 206
  param p95: U32 default 95 id 206 set opcode 5412 save opcode 5413
  product record r95: U32 id 206
  product container k95 id 206
  sync command c96 opcode 1180
  event e96 severity activity high id 180 format "e"
  telemetry t96: U32 id 180
  param p96: U32 default 96 id 180 set opcode 5360 save opcode 5361
  product record r96: U32 id 180
  product container k96 id 180
  sync command c97 opcode 1088
  event e97 severity fatal id 88 format "e"
  telemetry t97: U32 id 88
  param p97: U32 default 97 id 88 set opcode 5176 save opcode 5177
  product record r97: U32 id 88
  product container k97 id 88
  sync command c98 opcode 1124
  event e98 severity warning low id 124 format "e"
  telemetry t98: U32 id 124
  param p98: U32 default 98 id 124 set opcode 5248 save opcode 5249
  product record r98: U32 id 124
  product container k98 id 124
  sync command c99 opcode 1117
  event e99 severity activity high id 117 format "e"
  telemetry t99: U32 id 117
  param p99: U32 default 99 id 117 set opcode 5234 save opcode 5235
  product record r99: U32 id 117
  product container k99 id 117
}
instance c0: C base id 500000 queue size 10
instance c1: C base id 2200000 queue size 10
instance c2: C base id 2700000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets N {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets XUQ {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets EW {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets iB {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets Whq {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets Mc {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets Qruml {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets mjV {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets ipx {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets e {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets mj {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
  telemetry packets rf {
    packet H id 17008 group 3 { c0.t17
 c2.t51 
 c0.t17 }
    packet XC id 6728 group 3 { c2.t51
 c1.t34 
 c2.t51 }
    packet WV id 34232 group 1 { c2.t70
 c0.t14 
 c2.t70 }
    packet uWJoH id 824 group 4 { c2.t5
 c0.t60 
 c2.t5 }
    packet oAQ id 23624 group 2 { c0.t58
 c2.t56 
 c0.t58 }
    packet yfUGRBuodwHU id 10317 group 2 { c0.t63
 c2.t38 
 c0.t63 }
    packet n id 16762 group 2 { c1.t21
 c1.t58 
 c1.t21 }
    packet ncc id 1368 group 4 { c2.t35
 c2.t54 
 c2.t35 }
    packet B id 58287 group 2 { c1.t34
 c0.t86 
 c1.t34 }
    packet rQSnleVGrrRm id 37095 group 0 { c2.t43
 c2.t68 
 c2.t43 }
    packet s id 58174 group 4 { c2.t48
 c1.t63 
 c2.t48 }
    packet PnhP_DaQNzEb id 57640 group 1 { c0.t21
 c1.t37 
 c0.t21 }
    packet tqv id 41845 group 2 { c2.t61
 c0.t34 
 c2.t61 }
    packet cAXBi id 28917 group 2 { c2.t37
 c2.t27 
 c2.t37 }
    packet vs id 35185 group 1 { c1.t22
 c1.t48 
 c1.t22 }
    packet rJxcO id 39800 group 3 { c0.t14
 c0.t79 
 c0.t14 }
    packet Qt id 34014 group 1 { c2.t73
 c2.t7 
 c2.t73 }
    packet PG id 19365 group 0 { c1.t39
 c1.t20 
 c1.t39 }
    packet DalCxDtjCKhj id 11757 group 4 { c0.t28
 c0.t50 
 c0.t28 }
    packet ysiqwKfiKcMi id 31079 group 1 { c0.t61
 c0.t3 
 c0.t61 }
    packet tVhBz id 13655 group 3 { c2.t26
 c0.t93 
 c2.t26 }
    packet V id 49451 group 1 { c1.t84
 c2.t45 
 c1.t84 }
    packet pc id 18713 group 0 { c0.t60
 c1.t38 
 c0.t60 }
    packet q id 15053 group 1 { c2.t74
 c1.t26 
 c2.t74 }
    packet hguLE id 17413 group 2 { c0.t32
 c1.t9 
 c0.t32 }
    packet GsfKNgqrVSIt id 60924 group 4 { c1.t1
 c0.t27 
 c1.t1 }
    packet r id 23233 group 4 { c1.t51
 c0.t48 
 c1.t51 }
    packet p id 38302 group 0 { c0.t78
 c2.t71 
 c0.t78 }
    packet Q id 14659 group 1 { c1.t54
 c1.t16 
 c1.t54 }
    packet oz id 35551 group 1 { c2.t56
 c2.t19 
 c2.t56 }
    packet RO id 37366 group 4 { c0.t59
 c1.t86 
 c0.t59 }
    packet N id 6698 group 0 { c2.t63
 c2.t78 
 c2.t63 }
    packet RMG id 23423 group 2 { c0.t70
 c0.t77 
 c0.t70 }
    packet d id 9894 group 2 { c1.t56
 c2.t22 
 c1.t56 }
    packet XHmtSKJEVLsY id 28892 group 2 { c2.t18
 c2.t24 
 c2.t18 }
    packet X id 53811 group 1 { c1.t74
 c0.t84 
 c1.t74 }
    packet BFSuq id 46577 group 0 { c2.t38
 c2.t25 
 c2.t38 }
    packet tcWXPYpgFhws id 11726 group 4 { c0.t67
 c2.t60 
 c0.t67 }
    packet Oo id 35781 group 3 { c2.t99
 c2.t12 
 c2.t99 }
    packet Ul id 31172 group 1 { c1.t27
 c0.t5 
 c1.t27 }
    packet lBq id 51518 group 0 { c1.t31
 c2.t93 
 c1.t31 }
    packet Sb id 60112 group 0 { c1.t71
 c2.t76 
 c1.t71 }
    packet yM id 64906 group 3 { c0.t69
 c1.t73 
 c0.t69 }
    packet o id 14228 group 4 { c1.t58
 c2.t70 
 c1.t58 }
    packet KdXWy id 1521 group 2 { c1.t53
 c2.t43 
 c1.t53 }
    packet xkKhp id 22242 group 4 { c0.t35
 c2.t73 
 c0.t35 }
    packet P id 596 group 0 { c0.t38
 c2.t74 
 c0.t38 }
    packet GTrLMUNUeUXf id 32863 group 3 { c2.t83
 c0.t59 
 c2.t83 }
    packet E id 31981 group 4 { c1.t0
 c0.t67 
 c1.t0 }
    packet zF id 32709 group 2 { c1.t68
 c1.t53 
 c1.t68 }
    packet doUuprRupXwJ id 2567 group 0 { c2.t54
 c1.t94 
 c2.t54 }
    packet dF id 46947 group 1 { c1.t94
 c2.t11 
 c1.t94 }
    packet BCYxW id 25313 group 1 { c0.t45
 c0.t99 
 c0.t45 }
    packet wvRNVlSDZKUR id 42882 group 4 { c0.t39
 c1.t82 
 c0.t39 }
    packet EZ id 16331 group 3 { c1.t88
 c1.t36 
 c1.t88 }
    packet qS id 7000 group 3 { c1.t81
 c1.t29 
 c1.t81 }
    packet cRUYjtjwUccf id 35919 group 4 { c2.t66
 c0.t23 
 c2.t66 }
    packet QWCAWyjGhVjG id 24164 group 2 { c0.t86
 c0.t89 
 c0.t86 }
    packet NKckI id 59818 group 1 { c2.t11
 c1.t5 
 c2.t11 }
    packet nBICk id 61485 group 0 { c2.t94
 c2.t53 
 c2.t94 }
    packet ke id 31691 group 3 { c0.t85
 c1.t7 
 c0.t85 }
    packet RGRrtswcvmvM id 40672 group 3 { c1.t55
 c2.t17 
 c1.t55 }
    packet aN id 24295 group 3 { c0.t83
 c1.t23 
 c0.t83 }
    packet Vj id 14314 group 2 { c0.t22
 c0.t90 
 c0.t22 }
    packet n_ id 26974 group 3 { c2.t68
 c1.t57 
 c2.t68 }
    packet A id 10111 group 0 { c0.t99
 c2.t82 
 c0.t99 }
    packet ocsakDIMTOJH id 25093 group 4 { c0.t91
 c0.t65 
 c0.t91 }
    packet W_d id 28500 group 3 { c1.t78
 c0.t40 
 c1.t78 }
    packet u id 39912 group 0 { c0.t41
 c1.t15 
 c0.t41 }
    packet ls id 22302 group 2 { c1.t69
 c1.t76 
 c1.t69 }
    packet J id 32224 group 1 { c1.t44
 c0.t4 
 c1.t44 }
    packet UNIbV id 58549 group 4 { c1.t63
 c0.t42 
 c1.t63 }
    packet XdhoVndhisfB id 21698 group 2 { c1.t82
 c1.t92 
 c1.t82 }
    packet Bg id 4567 group 4 { c0.t46
 c2.t58 
 c0.t46 }
    packet O id 11271 group 3 { c2.t57
 c1.t65 
 c2.t57 }
    packet x id 12560 group 4 { c0.t62
 c1.t89 
 c0.t62 }
    packet aeFSW id 28006 group 0 { c0.t33
 c2.t1 
 c0.t33 }
    packet Owvtz id 62159 group 2 { c0.t73
 c0.t9 
 c0.t73 }
    packet NqgByqcgtakJ id 53664 group 2 { c1.t37
 c2.t52 
 c1.t37 }
    packet I id 7171 group 0 { c1.t36
 c2.t91 
 c1.t36 }
    packet t id 38567 group 2 { c2.t0
 c0.t72 
 c2.t0 }
    packet MFVmO id 24618 group 2 { c1.t41
 c0.t95 
 c1.t41 }
    packet tDyeg id 13977 group 0 { c0.t2
 c2.t3 
 c0.t2 }
    packet rNd id 29680 group 4 { c0.t97
 c0.t26 
 c0.t97 }
    packet AaPpl id 6747 group 0 { c0.t49
 c0.t31 
 c0.t49 }
    packet OY id 62899 group 0 { c0.t34
 c0.t1 
 c0.t34 }
    packet io id 6091 group 2 { c1.t29
 c2.t5 
 c1.t29 }
    packet xh id 5228 group 1 { c0.t75
 c2.t48 
 c0.t75 }
    packet B_DZTPOPGMzb id 57409 group 4 { c2.t59
 c1.t39 
 c2.t59 }
    packet cjU id 62161 group 1 { c2.t42
 c0.t32 
 c2.t42 }
    packet tT id 28134 group 0 { c0.t37
 c2.t63 
 c0.t37 }
    packet g id 61745 group 1 { c1.t80
 c2.t99 
 c1.t80 }
    packet cEUYM id 6585 group 3 { c2.t27
 c0.t35 
 c2.t27 }
    packet RitoeVsKUHSW id 18304 group 4 { c0.t23
 c0.t45 
 c0.t23 }
    packet cRPio id 21220 group 4 { c0.t55
 c2.t94 
 c0.t55 }
    packet rGB id 25439 group 2 { c2.t15
 c0.t91 
 c2.t15 }
    packet Iw id 26131 group 0 { c1.t14
 c0.t46 
 c1.t14 }
    packet aFYfNNwVgNaq id 40233 group 3 { c2.t67
 c2.t0 
 c2.t67 }
    packet mPPOg id 19379 group 2 { c0.t74
 c0.t75 
 c0.t74 }
    packet WIwVyhYGDzgR id 11346 group 3 { c1.t48
 c0.t55 
 c1.t48 }
  } omit {
    c2.t36
    c1.t45
    c2.t69
    c2.t89
    c1.t3
    c1.t10
    c1.t11
    c1.t66
    c1.t4
    c0.t57
    c1.t6
    c2.t64
    c2.t87
    c2.t2
    c2.t88
    c2.t62
    c2.t6
    c0.t81
    c2.t90
    c2.t8
    c2.t28
    c1.t67
    c1.t93
    c0.t71
    c2.t21
    c0.t44
    c2.t30
    c1.t95
    c2.t77
    c0.t20
    c0.t66
    c0.t10
    c2.t75
    c1.t62
    c2.t41
    c2.t13
    c0.t7
    c1.t33
    c0.t18
    c0.t53
    c2.t10
    c2.t84
    c1.t90
    c0.t64
    c2.t32
    c1.t50
    c1.t24
    c2.t65
    c1.t13
    c1.t18
    c1.t85
    c2.t40
    c1.t60
    c1.t17
    c2.t16
    c0.t54
    c2.t47
    c2.t92
    c0.t15
    c1.t61
    c1.t25
    c2.t9
    c0.t76
    c0.t6
    c2.t72
    c1.t46
    c0.t24
    c2.t23
    c1.t72
    c0.t12
    c2.t20
    c1.t30
    c1.t64
    c2.t34
    c2.t85
    c1.t97
    c2.t39
    c0.t68
    c1.t35
    c1.t83
    c2.t46
    c0.t8
    c2.t96
    c0.t29
    c0.t96
    c1.t40
    c2.t4
    c0.t16
    c0.t43
    c1.t42
    c0.t87
    c1.t91
    c0.t56
    c0.t80
    c1.t79
    c1.t87
    c1.t75
    c1.t52
    c2.t79
    c2.t86
    c2.t50
    c0.t88
    c2.t31
    c0.t13
    c1.t96
    c2.t97
    c1.t2
    c2.t49
    c1.t77
    c2.t29
    c0.t98
    c1.t47
    c0.t51
    c1.t70
    c0.t30
    c0.t36
    c1.t12
    c1.t59
    c1.t8
    c0.t82
    c0.t0
    c1.t98
    c0.t94
    c1.t43
    c2.t98
    c0.t19
    c1.t99
    c1.t19
    c1.t28
    c2.t44
    c0.t47
    c2.t55
    c1.t32
    c2.t95
    c2.t80
    c2.t14
    c0.t25
    c0.t92
    c2.t33
    c0.t11
    c1.t49
    c0.t52
    c2.t81
  }
}
