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

  sync command c0 opcode 1007
  event e0 severity diagnostic id 7 format "e"
  telemetry t0: U32 id 7
  param p0: U32 default 0 id 7 set opcode 5014 save opcode 5015
  product record r0: U32 id 7
  product container k0 id 7
  sync command c1 opcode 1004
  event e1 severity diagnostic id 4 format "e"
  telemetry t1: U32 id 4
  param p1: U32 default 1 id 4 set opcode 5008 save opcode 5009
  product record r1: U32 id 4
  product container k1 id 4
  sync command c2 opcode 1001
  event e2 severity command id 1 format "e"
  telemetry t2: U32 id 1
  param p2: U32 default 2 id 1 set opcode 5002 save opcode 5003
  product record r2: U32 id 1
  product container k2 id 1
  sync command c3 opcode 1127
  event e3 severity warning high id 127 format "e"
  telemetry t3: U32 id 127
  param p3: U32 default 3 id 127 set opcode 5254 save opcode 5255
  product record r3: U32 id 127
  product container k3 id 127
  sync command c4 opcode 1074
  event e4 severity warning high id 74 format "e"
  telemetry t4: U32 id 74
  param p4: U32 default 4 id 74 set opcode 5148 save opcode 5149
  product record r4: U32 id 74
  product container k4 id 74
  sync command c5 opcode 1084
  event e5 severity activity low id 84 format "e"
  telemetry t5: U32 id 84
  param p5: U32 default 5 id 84 set opcode 5168 save opcode 5169
  product record r5: U32 id 84
  product container k5 id 84
  sync command c6 opcode 1083
  event e6 severity activity high id 83 format "e"
  telemetry t6: U32 id 83
  param p6: U32 default 6 id 83 set opcode 5166 save opcode 5167
  product record r6: U32 id 83
  product container k6 id 83
  sync command c7 opcode 1032
  event e7 severity activity high id 32 format "e"
  telemetry t7: U32 id 32
  param p7: U32 default 7 id 32 set opcode 5064 save opcode 5065
  product record r7: U32 id 32
  product container k7 id 32
  sync command c8 opcode 1085
  event e8 severity activity high id 85 format "e"
  telemetry t8: U32 id 85
  param p8: U32 default 8 id 85 set opcode 5170 save opcode 5171
  product record r8: U32 id 85
  product container k8 id 85
  sync command c9 opcode 1025
  event e9 severity activity high id 25 format "e"
  telemetry t9: U32 id 25
  param p9: U32 default 9 id 25 set opcode 5050 save opcode 5051
  product record r9: U32 id 25
  product container k9 id 25
  sync command c10 opcode 1086
  event e10 severity activity low id 86 format "e"
  telemetry t10: U32 id 86
  param p10: U32 default 10 id 86 set opcode 5172 save opcode 5173
  product record r10: U32 id 86
  product container k10 id 86
  sync command c11 opcode 1099
  event e11 severity command id 99 format "e"
  telemetry t11: U32 id 99
  param p11: U32 default 11 id 99 set opcode 5198 save opcode 5199
  product record r11: U32 id 99
  product container k11 id 99
  sync command c12 opcode 1126
  event e12 severity activity low id 126 format "e"
  telemetry t12: U32 id 126
  param p12: U32 default 12 id 126 set opcode 5252 save opcode 5253
  product record r12: U32 id 126
  product container k12 id 126
  sync command c13 opcode 1096
  event e13 severity command id 96 format "e"
  telemetry t13: U32 id 96
  param p13: U32 default 13 id 96 set opcode 5192 save opcode 5193
  product record r13: U32 id 96
  product container k13 id 96
  sync command c14 opcode 1057
  event e14 severity warning high id 57 format "e"
  telemetry t14: U32 id 57
  param p14: U32 default 14 id 57 set opcode 5114 save opcode 5115
  product record r14: U32 id 57
  product container k14 id 57
  sync command c15 opcode 1034
  event e15 severity command id 34 format "e"
  telemetry t15: U32 id 34
  param p15: U32 default 15 id 34 set opcode 5068 save opcode 5069
  product record r15: U32 id 34
  product container k15 id 34
  sync command c16 opcode 1130
  event e16 severity activity low id 130 format "e"
  telemetry t16: U32 id 130
  param p16: U32 default 16 id 130 set opcode 5260 save opcode 5261
  product record r16: U32 id 130
  product container k16 id 130
  sync command c17 opcode 1111
  event e17 severity command id 111 format "e"
  telemetry t17: U32 id 111
  param p17: U32 default 17 id 111 set opcode 5222 save opcode 5223
  product record r17: U32 id 111
  product container k17 id 111
  sync command c18 opcode 1010
  event e18 severity fatal id 10 format "e"
  telemetry t18: U32 id 10
  param p18: U32 default 18 id 10 set opcode 5020 save opcode 5021
  product record r18: U32 id 10
  product container k18 id 10
  sync command c19 opcode 1067
  event e19 severity warning low id 67 format "e"
  telemetry t19: U32 id 67
  param p19: U32 default 19 id 67 set opcode 5134 save opcode 5135
  product record r19: U32 id 67
  product container k19 id 67
  sync command c20 opcode 1123
  event e20 severity warning low id 123 format "e"
  telemetry t20: U32 id 123
  param p20: U32 default 20 id 123 set opcode 5246 save opcode 5247
  product record r20: U32 id 123
  product container k20 id 123
  sync command c21 opcode 1107
  event e21 severity activity high id 107 format "e"
  telemetry t21: U32 id 107
  param p21: U32 default 21 id 107 set opcode 5214 save opcode 5215
  product record r21: U32 id 107
  product container k21 id 107
  sync command c22 opcode 1016
  event e22 severity diagnostic id 16 format "e"
  telemetry t22: U32 id 16
  param p22: U32 default 22 id 16 set opcode 5032 save opcode 5033
  product record r22: U32 id 16
  product container k22 id 16
  sync command c23 opcode 1033
  event e23 severity diagnostic id 33 format "e"
  telemetry t23: U32 id 33
  param p23: U32 default 23 id 33 set opcode 5066 save opcode 5067
  product record r23: U32 id 33
  product container k23 id 33
  sync command c24 opcode 1012
  event e24 severity fatal id 12 format "e"
  telemetry t24: U32 id 12
  param p24: U32 default 24 id 12 set opcode 5024 save opcode 5025
  product record r24: U32 id 12
  product container k24 id 12
  sync command c25 opcode 1022
  event e25 severity diagnostic id 22 format "e"
  telemetry t25: U32 id 22
  param p25: U32 default 25 id 22 set opcode 5044 save opcode 5045
  product record r25: U32 id 22
  product container k25 id 22
  sync command c26 opcode 1053
  event e26 severity fatal id 53 format "e"
  telemetry t26: U32 id 53
  param p26: U32 default 26 id 53 set opcode 5106 save opcode 5107
  product record r26: U32 id 53
  product container k26 id 53
  sync command c27 opcode 1120
  event e27 severity command id 120 format "e"
  telemetry t27: U32 id 120
  param p27: U32 default 27 id 120 set opcode 5240 save opcode 5241
  product record r27: U32 id 120
  product container k27 id 120
  sync command c28 opcode 1117
  event e28 severity warning high id 117 format "e"
  telemetry t28: U32 id 117
  param p28: U32 default 28 id 117 set opcode 5234 save opcode 5235
  product record r28: U32 id 117
  product container k28 id 117
  sync command c29 opcode 1017
  event e29 severity command id 17 format "e"
  telemetry t29: U32 id 17
  param p29: U32 default 29 id 17 set opcode 5034 save opcode 5035
  product record r29: U32 id 17
  product container k29 id 17
  sync command c30 opcode 1102
  event e30 severity activity low id 102 format "e"
  telemetry t30: U32 id 102
  param p30: U32 default 30 id 102 set opcode 5204 save opcode 5205
  product record r30: U32 id 102
  product container k30 id 102
  sync command c31 opcode 1061
  event e31 severity warning low id 61 format "e"
  telemetry t31: U32 id 61
  param p31: U32 default 31 id 61 set opcode 5122 save opcode 5123
  product record r31: U32 id 61
  product container k31 id 61
  sync command c32 opcode 1069
  event e32 severity activity high id 69 format "e"
  telemetry t32: U32 id 69
  param p32: U32 default 32 id 69 set opcode 5138 save opcode 5139
  product record r32: U32 id 69
  product container k32 id 69
}
instance c0: C base id 1800000 queue size 10
instance c1: C base id 1000000 queue size 10
instance c2: C base id 2500000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets LH {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets p {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets QO {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets niWwr {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets C_bHV {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets d {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets mNTDd {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets Y {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets uhq {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets jY {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets RHg {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
  telemetry packets d_ {
    packet aIJ id 32221 group 1 { c2.t32
 c2.t17 
 c2.t32 }
    packet VQ id 33026 group 0 { c2.t17
 c1.t21 
 c2.t17 }
    packet q id 56901 group 0 { c1.t29
 c2.t31 
 c1.t29 }
    packet tf id 48014 group 1 { c1.t31
 c0.t23 
 c1.t31 }
    packet BM id 45957 group 1 { c0.t1
 c2.t29 
 c0.t1 }
    packet Ul id 15631 group 4 { c1.t2
 c1.t12 
 c1.t2 }
    packet jT id 25859 group 3 { c2.t2
 c1.t0 
 c2.t2 }
    packet iT id 4063 group 3 { c1.t1
 c2.t3 
 c1.t1 }
    packet D id 56558 group 3 { c1.t21
 c1.t19 
 c1.t21 }
    packet ZxwtWssuQLat id 41501 group 0 { c0.t18
 c0.t12 
 c0.t18 }
    packet L id 31753 group 4 { c2.t25
 c1.t6 
 c2.t25 }
    packet A id 36759 group 2 { c0.t22
 c1.t30 
 c0.t22 }
    packet ULu id 43045 group 2 { c2.t18
 c0.t16 
 c2.t18 }
    packet j id 34396 group 3 { c0.t4
 c1.t16 
 c0.t4 }
    packet Qi id 45981 group 2 { c2.t5
 c2.t32 
 c2.t5 }
    packet pk id 3776 group 4 { c2.t31
 c1.t1 
 c2.t31 }
    packet sLkBI id 37911 group 4 { c1.t32
 c2.t5 
 c1.t32 }
    packet R id 15028 group 0 { c0.t7
 c2.t1 
 c0.t7 }
    packet FWhaN id 24003 group 0 { c0.t29
 c1.t13 
 c0.t29 }
    packet NmkvJ id 26996 group 1 { c0.t19
 c1.t10 
 c0.t19 }
    packet rNuEW id 4082 group 2 { c1.t17
 c0.t26 
 c1.t17 }
    packet wkrlT id 37727 group 1 { c2.t1
 c1.t20 
 c2.t1 }
    packet fhJeV id 8183 group 2 { c0.t23
 c0.t2 
 c0.t23 }
    packet k id 54736 group 1 { c1.t26
 c1.t14 
 c1.t26 }
    packet jJQzIOhPENmT id 41493 group 1 { c1.t5
 c2.t9 
 c1.t5 }
    packet V id 41993 group 0 { c1.t8
 c2.t28 
 c1.t8 }
    packet NLJVBybZIxbC id 14168 group 0 { c2.t19
 c2.t0 
 c2.t19 }
    packet m id 56751 group 2 { c0.t31
 c1.t9 
 c0.t31 }
    packet S id 46657 group 3 { c1.t13
 c0.t3 
 c1.t13 }
    packet F id 33378 group 1 { c2.t29
 c2.t2 
 c2.t29 }
    packet sOuwV id 45988 group 4 { c1.t4
 c0.t4 
 c1.t4 }
    packet H id 31888 group 0 { c1.t7
 c1.t17 
 c1.t7 }
    packet PjnKinhuJYpY id 8165 group 4 { c0.t0
 c0.t31 
 c0.t0 }
  } omit {
    c1.t24
    c1.t28
    c2.t10
    c2.t22
    c0.t32
    c2.t7
    c2.t14
    c2.t15
    c2.t4
    c0.t15
    c0.t8
    c0.t27
    c0.t21
    c2.t11
    c0.t11
    c1.t27
    c0.t6
    c0.t13
    c0.t17
    c2.t30
    c0.t28
    c2.t6
    c1.t18
    c1.t23
    c1.t25
    c2.t23
    c2.t21
    c2.t27
    c2.t8
    c1.t3
    c1.t22
    c0.t25
    c2.t13
    c0.t9
    c2.t12
    c2.t26
    c0.t20
    c2.t20
    c2.t24
    c0.t5
    c1.t15
    c0.t30
    c2.t16
    c0.t24
    c0.t14
    c0.t10
    c1.t11
  }
}
