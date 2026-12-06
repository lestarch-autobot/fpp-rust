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

  sync command c0 opcode 1009
  event e0 severity fatal id 9 format "e"
  telemetry t0: U32 id 9
  param p0: U32 default 0 id 9 set opcode 5018 save opcode 5019
  product record r0: U32 id 9
  product container k0 id 9
  sync command c1 opcode 1020
  event e1 severity command id 20 format "e"
  telemetry t1: U32 id 20
  param p1: U32 default 1 id 20 set opcode 5040 save opcode 5041
  product record r1: U32 id 20
  product container k1 id 20
  sync command c2 opcode 1208
  event e2 severity fatal id 208 format "e"
  telemetry t2: U32 id 208
  param p2: U32 default 2 id 208 set opcode 5416 save opcode 5417
  product record r2: U32 id 208
  product container k2 id 208
  sync command c3 opcode 1089
  event e3 severity command id 89 format "e"
  telemetry t3: U32 id 89
  param p3: U32 default 3 id 89 set opcode 5178 save opcode 5179
  product record r3: U32 id 89
  product container k3 id 89
  sync command c4 opcode 1190
  event e4 severity warning high id 190 format "e"
  telemetry t4: U32 id 190
  param p4: U32 default 4 id 190 set opcode 5380 save opcode 5381
  product record r4: U32 id 190
  product container k4 id 190
  sync command c5 opcode 1001
  event e5 severity activity high id 1 format "e"
  telemetry t5: U32 id 1
  param p5: U32 default 5 id 1 set opcode 5002 save opcode 5003
  product record r5: U32 id 1
  product container k5 id 1
  sync command c6 opcode 1146
  event e6 severity activity high id 146 format "e"
  telemetry t6: U32 id 146
  param p6: U32 default 6 id 146 set opcode 5292 save opcode 5293
  product record r6: U32 id 146
  product container k6 id 146
  sync command c7 opcode 1077
  event e7 severity fatal id 77 format "e"
  telemetry t7: U32 id 77
  param p7: U32 default 7 id 77 set opcode 5154 save opcode 5155
  product record r7: U32 id 77
  product container k7 id 77
  sync command c8 opcode 1067
  event e8 severity diagnostic id 67 format "e"
  telemetry t8: U32 id 67
  param p8: U32 default 8 id 67 set opcode 5134 save opcode 5135
  product record r8: U32 id 67
  product container k8 id 67
  sync command c9 opcode 1113
  event e9 severity activity high id 113 format "e"
  telemetry t9: U32 id 113
  param p9: U32 default 9 id 113 set opcode 5226 save opcode 5227
  product record r9: U32 id 113
  product container k9 id 113
  sync command c10 opcode 1249
  event e10 severity command id 249 format "e"
  telemetry t10: U32 id 249
  param p10: U32 default 10 id 249 set opcode 5498 save opcode 5499
  product record r10: U32 id 249
  product container k10 id 249
  sync command c11 opcode 1015
  event e11 severity fatal id 15 format "e"
  telemetry t11: U32 id 15
  param p11: U32 default 11 id 15 set opcode 5030 save opcode 5031
  product record r11: U32 id 15
  product container k11 id 15
  sync command c12 opcode 1094
  event e12 severity diagnostic id 94 format "e"
  telemetry t12: U32 id 94
  param p12: U32 default 12 id 94 set opcode 5188 save opcode 5189
  product record r12: U32 id 94
  product container k12 id 94
  sync command c13 opcode 1128
  event e13 severity warning high id 128 format "e"
  telemetry t13: U32 id 128
  param p13: U32 default 13 id 128 set opcode 5256 save opcode 5257
  product record r13: U32 id 128
  product container k13 id 128
  sync command c14 opcode 1097
  event e14 severity fatal id 97 format "e"
  telemetry t14: U32 id 97
  param p14: U32 default 14 id 97 set opcode 5194 save opcode 5195
  product record r14: U32 id 97
  product container k14 id 97
  sync command c15 opcode 1149
  event e15 severity warning high id 149 format "e"
  telemetry t15: U32 id 149
  param p15: U32 default 15 id 149 set opcode 5298 save opcode 5299
  product record r15: U32 id 149
  product container k15 id 149
  sync command c16 opcode 1034
  event e16 severity activity low id 34 format "e"
  telemetry t16: U32 id 34
  param p16: U32 default 16 id 34 set opcode 5068 save opcode 5069
  product record r16: U32 id 34
  product container k16 id 34
  sync command c17 opcode 1075
  event e17 severity warning high id 75 format "e"
  telemetry t17: U32 id 75
  param p17: U32 default 17 id 75 set opcode 5150 save opcode 5151
  product record r17: U32 id 75
  product container k17 id 75
  sync command c18 opcode 1042
  event e18 severity warning high id 42 format "e"
  telemetry t18: U32 id 42
  param p18: U32 default 18 id 42 set opcode 5084 save opcode 5085
  product record r18: U32 id 42
  product container k18 id 42
  sync command c19 opcode 1239
  event e19 severity warning high id 239 format "e"
  telemetry t19: U32 id 239
  param p19: U32 default 19 id 239 set opcode 5478 save opcode 5479
  product record r19: U32 id 239
  product container k19 id 239
  sync command c20 opcode 1032
  event e20 severity diagnostic id 32 format "e"
  telemetry t20: U32 id 32
  param p20: U32 default 20 id 32 set opcode 5064 save opcode 5065
  product record r20: U32 id 32
  product container k20 id 32
  sync command c21 opcode 1158
  event e21 severity activity high id 158 format "e"
  telemetry t21: U32 id 158
  param p21: U32 default 21 id 158 set opcode 5316 save opcode 5317
  product record r21: U32 id 158
  product container k21 id 158
  sync command c22 opcode 1064
  event e22 severity command id 64 format "e"
  telemetry t22: U32 id 64
  param p22: U32 default 22 id 64 set opcode 5128 save opcode 5129
  product record r22: U32 id 64
  product container k22 id 64
  sync command c23 opcode 1025
  event e23 severity diagnostic id 25 format "e"
  telemetry t23: U32 id 25
  param p23: U32 default 23 id 25 set opcode 5050 save opcode 5051
  product record r23: U32 id 25
  product container k23 id 25
  sync command c24 opcode 1165
  event e24 severity warning low id 165 format "e"
  telemetry t24: U32 id 165
  param p24: U32 default 24 id 165 set opcode 5330 save opcode 5331
  product record r24: U32 id 165
  product container k24 id 165
  sync command c25 opcode 1153
  event e25 severity activity high id 153 format "e"
  telemetry t25: U32 id 153
  param p25: U32 default 25 id 153 set opcode 5306 save opcode 5307
  product record r25: U32 id 153
  product container k25 id 153
  sync command c26 opcode 1187
  event e26 severity diagnostic id 187 format "e"
  telemetry t26: U32 id 187
  param p26: U32 default 26 id 187 set opcode 5374 save opcode 5375
  product record r26: U32 id 187
  product container k26 id 187
  sync command c27 opcode 1061
  event e27 severity diagnostic id 61 format "e"
  telemetry t27: U32 id 61
  param p27: U32 default 27 id 61 set opcode 5122 save opcode 5123
  product record r27: U32 id 61
  product container k27 id 61
  sync command c28 opcode 1019
  event e28 severity fatal id 19 format "e"
  telemetry t28: U32 id 19
  param p28: U32 default 28 id 19 set opcode 5038 save opcode 5039
  product record r28: U32 id 19
  product container k28 id 19
  sync command c29 opcode 1063
  event e29 severity warning low id 63 format "e"
  telemetry t29: U32 id 63
  param p29: U32 default 29 id 63 set opcode 5126 save opcode 5127
  product record r29: U32 id 63
  product container k29 id 63
  sync command c30 opcode 1007
  event e30 severity command id 7 format "e"
  telemetry t30: U32 id 7
  param p30: U32 default 30 id 7 set opcode 5014 save opcode 5015
  product record r30: U32 id 7
  product container k30 id 7
  sync command c31 opcode 1027
  event e31 severity warning high id 27 format "e"
  telemetry t31: U32 id 27
  param p31: U32 default 31 id 27 set opcode 5054 save opcode 5055
  product record r31: U32 id 27
  product container k31 id 27
  sync command c32 opcode 1198
  event e32 severity activity low id 198 format "e"
  telemetry t32: U32 id 198
  param p32: U32 default 32 id 198 set opcode 5396 save opcode 5397
  product record r32: U32 id 198
  product container k32 id 198
  sync command c33 opcode 1145
  event e33 severity command id 145 format "e"
  telemetry t33: U32 id 145
  param p33: U32 default 33 id 145 set opcode 5290 save opcode 5291
  product record r33: U32 id 145
  product container k33 id 145
  sync command c34 opcode 1029
  event e34 severity activity low id 29 format "e"
  telemetry t34: U32 id 29
  param p34: U32 default 34 id 29 set opcode 5058 save opcode 5059
  product record r34: U32 id 29
  product container k34 id 29
  sync command c35 opcode 1251
  event e35 severity warning high id 251 format "e"
  telemetry t35: U32 id 251
  param p35: U32 default 35 id 251 set opcode 5502 save opcode 5503
  product record r35: U32 id 251
  product container k35 id 251
  sync command c36 opcode 1253
  event e36 severity diagnostic id 253 format "e"
  telemetry t36: U32 id 253
  param p36: U32 default 36 id 253 set opcode 5506 save opcode 5507
  product record r36: U32 id 253
  product container k36 id 253
  sync command c37 opcode 1088
  event e37 severity diagnostic id 88 format "e"
  telemetry t37: U32 id 88
  param p37: U32 default 37 id 88 set opcode 5176 save opcode 5177
  product record r37: U32 id 88
  product container k37 id 88
  sync command c38 opcode 1191
  event e38 severity fatal id 191 format "e"
  telemetry t38: U32 id 191
  param p38: U32 default 38 id 191 set opcode 5382 save opcode 5383
  product record r38: U32 id 191
  product container k38 id 191
  sync command c39 opcode 1147
  event e39 severity warning low id 147 format "e"
  telemetry t39: U32 id 147
  param p39: U32 default 39 id 147 set opcode 5294 save opcode 5295
  product record r39: U32 id 147
  product container k39 id 147
  sync command c40 opcode 1209
  event e40 severity activity low id 209 format "e"
  telemetry t40: U32 id 209
  param p40: U32 default 40 id 209 set opcode 5418 save opcode 5419
  product record r40: U32 id 209
  product container k40 id 209
  sync command c41 opcode 1059
  event e41 severity activity low id 59 format "e"
  telemetry t41: U32 id 59
  param p41: U32 default 41 id 59 set opcode 5118 save opcode 5119
  product record r41: U32 id 59
  product container k41 id 59
  sync command c42 opcode 1091
  event e42 severity diagnostic id 91 format "e"
  telemetry t42: U32 id 91
  param p42: U32 default 42 id 91 set opcode 5182 save opcode 5183
  product record r42: U32 id 91
  product container k42 id 91
  sync command c43 opcode 1136
  event e43 severity diagnostic id 136 format "e"
  telemetry t43: U32 id 136
  param p43: U32 default 43 id 136 set opcode 5272 save opcode 5273
  product record r43: U32 id 136
  product container k43 id 136
  sync command c44 opcode 1229
  event e44 severity warning high id 229 format "e"
  telemetry t44: U32 id 229
  param p44: U32 default 44 id 229 set opcode 5458 save opcode 5459
  product record r44: U32 id 229
  product container k44 id 229
  sync command c45 opcode 1116
  event e45 severity command id 116 format "e"
  telemetry t45: U32 id 116
  param p45: U32 default 45 id 116 set opcode 5232 save opcode 5233
  product record r45: U32 id 116
  product container k45 id 116
  sync command c46 opcode 1267
  event e46 severity diagnostic id 267 format "e"
  telemetry t46: U32 id 267
  param p46: U32 default 46 id 267 set opcode 5534 save opcode 5535
  product record r46: U32 id 267
  product container k46 id 267
  sync command c47 opcode 1170
  event e47 severity command id 170 format "e"
  telemetry t47: U32 id 170
  param p47: U32 default 47 id 170 set opcode 5340 save opcode 5341
  product record r47: U32 id 170
  product container k47 id 170
  sync command c48 opcode 1122
  event e48 severity diagnostic id 122 format "e"
  telemetry t48: U32 id 122
  param p48: U32 default 48 id 122 set opcode 5244 save opcode 5245
  product record r48: U32 id 122
  product container k48 id 122
  sync command c49 opcode 1159
  event e49 severity diagnostic id 159 format "e"
  telemetry t49: U32 id 159
  param p49: U32 default 49 id 159 set opcode 5318 save opcode 5319
  product record r49: U32 id 159
  product container k49 id 159
  sync command c50 opcode 1012
  event e50 severity warning high id 12 format "e"
  telemetry t50: U32 id 12
  param p50: U32 default 50 id 12 set opcode 5024 save opcode 5025
  product record r50: U32 id 12
  product container k50 id 12
  sync command c51 opcode 1186
  event e51 severity warning low id 186 format "e"
  telemetry t51: U32 id 186
  param p51: U32 default 51 id 186 set opcode 5372 save opcode 5373
  product record r51: U32 id 186
  product container k51 id 186
  sync command c52 opcode 1010
  event e52 severity warning low id 10 format "e"
  telemetry t52: U32 id 10
  param p52: U32 default 52 id 10 set opcode 5020 save opcode 5021
  product record r52: U32 id 10
  product container k52 id 10
  sync command c53 opcode 1164
  event e53 severity command id 164 format "e"
  telemetry t53: U32 id 164
  param p53: U32 default 53 id 164 set opcode 5328 save opcode 5329
  product record r53: U32 id 164
  product container k53 id 164
  sync command c54 opcode 1044
  event e54 severity fatal id 44 format "e"
  telemetry t54: U32 id 44
  param p54: U32 default 54 id 44 set opcode 5088 save opcode 5089
  product record r54: U32 id 44
  product container k54 id 44
  sync command c55 opcode 1114
  event e55 severity warning low id 114 format "e"
  telemetry t55: U32 id 114
  param p55: U32 default 55 id 114 set opcode 5228 save opcode 5229
  product record r55: U32 id 114
  product container k55 id 114
  sync command c56 opcode 1120
  event e56 severity warning high id 120 format "e"
  telemetry t56: U32 id 120
  param p56: U32 default 56 id 120 set opcode 5240 save opcode 5241
  product record r56: U32 id 120
  product container k56 id 120
  sync command c57 opcode 1051
  event e57 severity warning low id 51 format "e"
  telemetry t57: U32 id 51
  param p57: U32 default 57 id 51 set opcode 5102 save opcode 5103
  product record r57: U32 id 51
  product container k57 id 51
  sync command c58 opcode 1228
  event e58 severity warning low id 228 format "e"
  telemetry t58: U32 id 228
  param p58: U32 default 58 id 228 set opcode 5456 save opcode 5457
  product record r58: U32 id 228
  product container k58 id 228
  sync command c59 opcode 1222
  event e59 severity activity low id 222 format "e"
  telemetry t59: U32 id 222
  param p59: U32 default 59 id 222 set opcode 5444 save opcode 5445
  product record r59: U32 id 222
  product container k59 id 222
  sync command c60 opcode 1098
  event e60 severity command id 98 format "e"
  telemetry t60: U32 id 98
  param p60: U32 default 60 id 98 set opcode 5196 save opcode 5197
  product record r60: U32 id 98
  product container k60 id 98
  sync command c61 opcode 1017
  event e61 severity warning low id 17 format "e"
  telemetry t61: U32 id 17
  param p61: U32 default 61 id 17 set opcode 5034 save opcode 5035
  product record r61: U32 id 17
  product container k61 id 17
  sync command c62 opcode 1086
  event e62 severity activity high id 86 format "e"
  telemetry t62: U32 id 86
  param p62: U32 default 62 id 86 set opcode 5172 save opcode 5173
  product record r62: U32 id 86
  product container k62 id 86
  sync command c63 opcode 1125
  event e63 severity diagnostic id 125 format "e"
  telemetry t63: U32 id 125
  param p63: U32 default 63 id 125 set opcode 5250 save opcode 5251
  product record r63: U32 id 125
  product container k63 id 125
  sync command c64 opcode 1039
  event e64 severity warning high id 39 format "e"
  telemetry t64: U32 id 39
  param p64: U32 default 64 id 39 set opcode 5078 save opcode 5079
  product record r64: U32 id 39
  product container k64 id 39
}
instance c0: C base id 3400000 queue size 10
instance c1: C base id 1900000 queue size 10
instance c2: C base id 800000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets Y {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets Vlw {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets INxtV {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets RMiSS {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets oy {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets O {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets S {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets oDZaCeXsfGuU {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets A {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets rw {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets ox {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
  telemetry packets FOpwLFSltAKv {
    packet yqNlwKbntKZq id 32783 group 3 { c1.t27
 c0.t36 
 c1.t27 }
    packet sfL id 26314 group 4 { c0.t36
 c0.t52 
 c0.t36 }
    packet lNXEA id 12601 group 0 { c0.t28
 c2.t34 
 c0.t28 }
    packet DG id 59038 group 1 { c0.t3
 c1.t51 
 c0.t3 }
    packet m id 14617 group 0 { c0.t0
 c2.t45 
 c0.t0 }
    packet mSO id 32755 group 2 { c0.t37
 c0.t33 
 c0.t37 }
    packet jTE id 36885 group 0 { c1.t25
 c2.t52 
 c1.t25 }
    packet wn id 14275 group 0 { c1.t37
 c1.t0 
 c1.t37 }
    packet W id 10926 group 0 { c0.t52
 c1.t35 
 c0.t52 }
    packet YlE id 31756 group 4 { c1.t14
 c0.t51 
 c1.t14 }
    packet Zy id 30154 group 3 { c2.t14
 c2.t13 
 c2.t14 }
    packet X id 12824 group 4 { c0.t46
 c1.t26 
 c0.t46 }
    packet kp id 19858 group 1 { c0.t53
 c1.t8 
 c0.t53 }
    packet nz id 30868 group 2 { c2.t59
 c0.t16 
 c2.t59 }
    packet F id 17201 group 0 { c2.t2
 c2.t60 
 c2.t2 }
    packet wVH id 11235 group 3 { c2.t34
 c2.t26 
 c2.t34 }
    packet MK id 48294 group 0 { c2.t42
 c2.t43 
 c2.t42 }
    packet cP id 55331 group 2 { c2.t64
 c0.t32 
 c2.t64 }
    packet oT id 4291 group 1 { c1.t41
 c1.t21 
 c1.t41 }
    packet HxaRO id 9744 group 0 { c0.t62
 c2.t58 
 c0.t62 }
    packet Cf id 53544 group 0 { c1.t59
 c0.t23 
 c1.t59 }
    packet UhiNb id 23550 group 3 { c1.t54
 c2.t1 
 c1.t54 }
    packet pl id 54913 group 2 { c1.t51
 c0.t5 
 c1.t51 }
    packet NNCCnIBBi_Xp id 3193 group 4 { c0.t54
 c2.t25 
 c0.t54 }
    packet eQ id 22725 group 2 { c1.t17
 c0.t21 
 c1.t17 }
    packet Ks id 36016 group 0 { c1.t4
 c2.t41 
 c1.t4 }
    packet Icj id 7134 group 4 { c1.t55
 c1.t2 
 c1.t55 }
    packet Ul id 42744 group 2 { c2.t29
 c1.t10 
 c2.t29 }
    packet Pandi id 11682 group 2 { c0.t55
 c0.t28 
 c0.t55 }
    packet qy id 51458 group 1 { c2.t45
 c1.t14 
 c2.t45 }
    packet NI id 30788 group 0 { c1.t5
 c2.t42 
 c1.t5 }
    packet rS id 12623 group 4 { c2.t16
 c0.t54 
 c2.t16 }
    packet bd id 28719 group 3 { c1.t18
 c1.t5 
 c1.t18 }
    packet QsDgI id 18507 group 3 { c0.t25
 c0.t59 
 c0.t25 }
    packet eNHkeKYWnTAr id 6097 group 0 { c1.t48
 c0.t31 
 c1.t48 }
    packet ofa id 10750 group 2 { c0.t60
 c0.t19 
 c0.t60 }
    packet GEyrT id 4629 group 1 { c0.t33
 c0.t4 
 c0.t33 }
    packet pzefr id 8239 group 0 { c0.t59
 c1.t40 
 c0.t59 }
    packet I id 14931 group 4 { c0.t35
 c1.t63 
 c0.t35 }
    packet H id 19347 group 4 { c2.t5
 c2.t50 
 c2.t5 }
    packet dq id 53752 group 2 { c0.t8
 c2.t46 
 c0.t8 }
    packet qQtgd id 37274 group 2 { c0.t9
 c1.t11 
 c0.t9 }
    packet sdK id 65234 group 3 { c1.t58
 c1.t62 
 c1.t58 }
    packet O id 46219 group 1 { c2.t52
 c2.t4 
 c2.t52 }
    packet QIAXgOJ_RXZO id 45419 group 3 { c0.t31
 c2.t19 
 c0.t31 }
    packet TnijU_OBMcLV id 55259 group 0 { c1.t33
 c2.t38 
 c1.t33 }
    packet cSibM id 44961 group 2 { c0.t48
 c2.t8 
 c0.t48 }
    packet gQ id 7445 group 3 { c2.t11
 c0.t41 
 c2.t11 }
    packet VIgHW id 8326 group 0 { c2.t53
 c1.t52 
 c2.t53 }
    packet QqjLTOctJhTV id 35285 group 3 { c0.t26
 c1.t3 
 c0.t26 }
    packet Pb id 39257 group 0 { c1.t0
 c2.t57 
 c1.t0 }
    packet KYw id 18953 group 1 { c0.t19
 c0.t2 
 c0.t19 }
    packet aOIPskPheorB id 10619 group 2 { c0.t57
 c2.t49 
 c0.t57 }
    packet vVVtu id 43679 group 2 { c1.t53
 c0.t13 
 c1.t53 }
    packet x id 34908 group 2 { c0.t44
 c2.t24 
 c0.t44 }
    packet Otx id 45971 group 3 { c2.t47
 c0.t11 
 c2.t47 }
    packet tb id 43717 group 1 { c0.t39
 c0.t3 
 c0.t39 }
    packet E id 13698 group 3 { c1.t35
 c2.t14 
 c1.t35 }
    packet skLee id 19681 group 0 { c0.t4
 c2.t64 
 c0.t4 }
    packet e_QqwsUQbWcc id 13026 group 3 { c2.t32
 c1.t17 
 c2.t32 }
    packet SK id 11842 group 0 { c1.t60
 c2.t16 
 c1.t60 }
    packet jNEBdfIluWLn id 44585 group 2 { c1.t32
 c0.t35 
 c1.t32 }
    packet x_uhH id 58809 group 2 { c1.t42
 c1.t33 
 c1.t42 }
    packet HSLgKHDZdVyq id 65093 group 1 { c0.t38
 c0.t57 
 c0.t38 }
    packet xqE id 7420 group 3 { c0.t51
 c2.t32 
 c0.t51 }
  } omit {
    c2.t37
    c1.t34
    c0.t24
    c2.t7
    c0.t63
    c1.t23
    c1.t6
    c1.t15
    c0.t20
    c2.t61
    c2.t55
    c1.t44
    c2.t18
    c0.t34
    c1.t30
    c1.t16
    c0.t27
    c2.t17
    c1.t56
    c1.t45
    c1.t1
    c2.t30
    c0.t29
    c0.t47
    c0.t1
    c1.t29
    c2.t21
    c1.t22
    c1.t49
    c2.t48
    c0.t17
    c1.t20
    c0.t12
    c2.t36
    c0.t22
    c0.t6
    c2.t51
    c2.t62
    c1.t12
    c2.t3
    c1.t39
    c0.t10
    c0.t42
    c2.t23
    c0.t58
    c2.t44
    c2.t12
    c2.t63
    c1.t9
    c2.t27
    c2.t20
    c2.t0
    c2.t15
    c0.t7
    c1.t19
    c0.t45
    c1.t36
    c0.t61
    c0.t56
    c1.t61
    c2.t31
    c1.t57
    c1.t24
    c2.t10
    c0.t64
    c0.t14
    c1.t46
    c2.t6
    c0.t50
    c1.t64
    c2.t22
    c2.t54
    c1.t47
    c2.t39
    c1.t28
    c2.t56
    c1.t50
    c2.t9
    c2.t35
    c1.t31
    c1.t13
    c0.t18
    c2.t40
    c1.t43
    c2.t33
    c0.t30
    c1.t7
    c0.t43
    c0.t49
    c0.t15
    c2.t28
    c1.t38
    c0.t40
  }
}
