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

  sync command c0 opcode 1031
  event e0 severity activity high id 31 format "e"
  telemetry t0: U32 id 31
  param p0: U32 default 0 id 31 set opcode 5062 save opcode 5063
  product record r0: U32 id 31
  product container k0 id 31
  sync command c1 opcode 1088
  event e1 severity diagnostic id 88 format "e"
  telemetry t1: U32 id 88
  param p1: U32 default 1 id 88 set opcode 5176 save opcode 5177
  product record r1: U32 id 88
  product container k1 id 88
  sync command c2 opcode 1049
  event e2 severity fatal id 49 format "e"
  telemetry t2: U32 id 49
  param p2: U32 default 2 id 49 set opcode 5098 save opcode 5099
  product record r2: U32 id 49
  product container k2 id 49
  sync command c3 opcode 1074
  event e3 severity warning low id 74 format "e"
  telemetry t3: U32 id 74
  param p3: U32 default 3 id 74 set opcode 5148 save opcode 5149
  product record r3: U32 id 74
  product container k3 id 74
  sync command c4 opcode 1097
  event e4 severity command id 97 format "e"
  telemetry t4: U32 id 97
  param p4: U32 default 4 id 97 set opcode 5194 save opcode 5195
  product record r4: U32 id 97
  product container k4 id 97
  sync command c5 opcode 1128
  event e5 severity command id 128 format "e"
  telemetry t5: U32 id 128
  param p5: U32 default 5 id 128 set opcode 5256 save opcode 5257
  product record r5: U32 id 128
  product container k5 id 128
  sync command c6 opcode 1098
  event e6 severity fatal id 98 format "e"
  telemetry t6: U32 id 98
  param p6: U32 default 6 id 98 set opcode 5196 save opcode 5197
  product record r6: U32 id 98
  product container k6 id 98
  sync command c7 opcode 1021
  event e7 severity activity low id 21 format "e"
  telemetry t7: U32 id 21
  param p7: U32 default 7 id 21 set opcode 5042 save opcode 5043
  product record r7: U32 id 21
  product container k7 id 21
  sync command c8 opcode 1005
  event e8 severity diagnostic id 5 format "e"
  telemetry t8: U32 id 5
  param p8: U32 default 8 id 5 set opcode 5010 save opcode 5011
  product record r8: U32 id 5
  product container k8 id 5
  sync command c9 opcode 1109
  event e9 severity warning low id 109 format "e"
  telemetry t9: U32 id 109
  param p9: U32 default 9 id 109 set opcode 5218 save opcode 5219
  product record r9: U32 id 109
  product container k9 id 109
  sync command c10 opcode 1085
  event e10 severity warning high id 85 format "e"
  telemetry t10: U32 id 85
  param p10: U32 default 10 id 85 set opcode 5170 save opcode 5171
  product record r10: U32 id 85
  product container k10 id 85
  sync command c11 opcode 1015
  event e11 severity command id 15 format "e"
  telemetry t11: U32 id 15
  param p11: U32 default 11 id 15 set opcode 5030 save opcode 5031
  product record r11: U32 id 15
  product container k11 id 15
  sync command c12 opcode 1093
  event e12 severity activity low id 93 format "e"
  telemetry t12: U32 id 93
  param p12: U32 default 12 id 93 set opcode 5186 save opcode 5187
  product record r12: U32 id 93
  product container k12 id 93
  sync command c13 opcode 1054
  event e13 severity diagnostic id 54 format "e"
  telemetry t13: U32 id 54
  param p13: U32 default 13 id 54 set opcode 5108 save opcode 5109
  product record r13: U32 id 54
  product container k13 id 54
  sync command c14 opcode 1026
  event e14 severity activity high id 26 format "e"
  telemetry t14: U32 id 26
  param p14: U32 default 14 id 26 set opcode 5052 save opcode 5053
  product record r14: U32 id 26
  product container k14 id 26
  sync command c15 opcode 1018
  event e15 severity warning low id 18 format "e"
  telemetry t15: U32 id 18
  param p15: U32 default 15 id 18 set opcode 5036 save opcode 5037
  product record r15: U32 id 18
  product container k15 id 18
  sync command c16 opcode 1131
  event e16 severity diagnostic id 131 format "e"
  telemetry t16: U32 id 131
  param p16: U32 default 16 id 131 set opcode 5262 save opcode 5263
  product record r16: U32 id 131
  product container k16 id 131
  sync command c17 opcode 1048
  event e17 severity diagnostic id 48 format "e"
  telemetry t17: U32 id 48
  param p17: U32 default 17 id 48 set opcode 5096 save opcode 5097
  product record r17: U32 id 48
  product container k17 id 48
  sync command c18 opcode 1112
  event e18 severity warning high id 112 format "e"
  telemetry t18: U32 id 112
  param p18: U32 default 18 id 112 set opcode 5224 save opcode 5225
  product record r18: U32 id 112
  product container k18 id 112
  sync command c19 opcode 1039
  event e19 severity activity low id 39 format "e"
  telemetry t19: U32 id 39
  param p19: U32 default 19 id 39 set opcode 5078 save opcode 5079
  product record r19: U32 id 39
  product container k19 id 39
  sync command c20 opcode 1117
  event e20 severity activity low id 117 format "e"
  telemetry t20: U32 id 117
  param p20: U32 default 20 id 117 set opcode 5234 save opcode 5235
  product record r20: U32 id 117
  product container k20 id 117
  sync command c21 opcode 1118
  event e21 severity activity low id 118 format "e"
  telemetry t21: U32 id 118
  param p21: U32 default 21 id 118 set opcode 5236 save opcode 5237
  product record r21: U32 id 118
  product container k21 id 118
  sync command c22 opcode 1091
  event e22 severity command id 91 format "e"
  telemetry t22: U32 id 91
  param p22: U32 default 22 id 91 set opcode 5182 save opcode 5183
  product record r22: U32 id 91
  product container k22 id 91
  sync command c23 opcode 1113
  event e23 severity command id 113 format "e"
  telemetry t23: U32 id 113
  param p23: U32 default 23 id 113 set opcode 5226 save opcode 5227
  product record r23: U32 id 113
  product container k23 id 113
  sync command c24 opcode 1069
  event e24 severity command id 69 format "e"
  telemetry t24: U32 id 69
  param p24: U32 default 24 id 69 set opcode 5138 save opcode 5139
  product record r24: U32 id 69
  product container k24 id 69
  sync command c25 opcode 1075
  event e25 severity warning high id 75 format "e"
  telemetry t25: U32 id 75
  param p25: U32 default 25 id 75 set opcode 5150 save opcode 5151
  product record r25: U32 id 75
  product container k25 id 75
  sync command c26 opcode 1115
  event e26 severity command id 115 format "e"
  telemetry t26: U32 id 115
  param p26: U32 default 26 id 115 set opcode 5230 save opcode 5231
  product record r26: U32 id 115
  product container k26 id 115
  sync command c27 opcode 1099
  event e27 severity activity high id 99 format "e"
  telemetry t27: U32 id 99
  param p27: U32 default 27 id 99 set opcode 5198 save opcode 5199
  product record r27: U32 id 99
  product container k27 id 99
  sync command c28 opcode 1034
  event e28 severity warning low id 34 format "e"
  telemetry t28: U32 id 34
  param p28: U32 default 28 id 34 set opcode 5068 save opcode 5069
  product record r28: U32 id 34
  product container k28 id 34
  sync command c29 opcode 1094
  event e29 severity activity low id 94 format "e"
  telemetry t29: U32 id 94
  param p29: U32 default 29 id 94 set opcode 5188 save opcode 5189
  product record r29: U32 id 94
  product container k29 id 94
  sync command c30 opcode 1004
  event e30 severity activity high id 4 format "e"
  telemetry t30: U32 id 4
  param p30: U32 default 30 id 4 set opcode 5008 save opcode 5009
  product record r30: U32 id 4
  product container k30 id 4
}
instance c0: C base id 1500000 queue size 10
instance c1: C base id 3900000 queue size 10
instance c2: C base id 4400000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets ABWUg {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets x {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets DxcMQ {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets L {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets ur {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets vNUtE {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets LzoNfHFjBHpa {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets xU {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets RNG {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets j {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets gq {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
  telemetry packets V {
    packet vA id 60976 group 0 { c1.t28
 c0.t27 
 c1.t28 }
    packet urMC_QAvelPo id 47048 group 4 { c0.t27
 c1.t18 
 c0.t27 }
    packet W id 7456 group 1 { c2.t27
 c2.t15 
 c2.t27 }
    packet gTYtrQXCBmfG id 51374 group 3 { c2.t20
 c2.t6 
 c2.t20 }
    packet v id 42238 group 2 { c2.t23
 c1.t16 
 c2.t23 }
    packet IFEwjSBEjdqM id 51005 group 0 { c1.t15
 c0.t17 
 c1.t15 }
    packet ut id 26501 group 2 { c0.t5
 c0.t3 
 c0.t5 }
    packet dXu id 54786 group 1 { c1.t1
 c2.t29 
 c1.t1 }
    packet S id 28708 group 1 { c1.t18
 c2.t19 
 c1.t18 }
    packet N_SoJ id 7602 group 4 { c0.t11
 c0.t12 
 c0.t11 }
    packet LLX id 58481 group 3 { c2.t4
 c1.t0 
 c2.t4 }
    packet q id 5090 group 2 { c0.t22
 c0.t0 
 c0.t22 }
    packet I id 54019 group 4 { c1.t21
 c1.t22 
 c1.t21 }
    packet Yy id 59109 group 3 { c2.t2
 c1.t30 
 c2.t2 }
    packet CIu id 52622 group 3 { c0.t21
 c0.t5 
 c0.t21 }
    packet MRqVePNkjSjE id 17817 group 1 { c2.t15
 c2.t2 
 c2.t15 }
    packet U_T id 41761 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet VjBDllDGiRLw id 56115 group 0 { c0.t28
 c1.t24 
 c0.t28 }
    packet yFm_EvaFxQWm id 31379 group 4 { c1.t23
 c2.t8 
 c1.t23 }
    packet iEtkn id 33760 group 1 { c1.t14
 c0.t15 
 c1.t14 }
    packet gVDLF id 11916 group 1 { c1.t11
 c1.t25 
 c1.t11 }
    packet iY id 59452 group 4 { c0.t7
 c2.t5 
 c0.t7 }
    packet Ms_ke id 7319 group 0 { c2.t6
 c0.t1 
 c2.t6 }
    packet b id 17993 group 1 { c2.t10
 c1.t20 
 c2.t10 }
    packet dwKlpexAAtHd id 40202 group 4 { c0.t10
 c2.t26 
 c0.t10 }
    packet z_ id 25711 group 0 { c0.t9
 c0.t8 
 c0.t9 }
    packet e id 16405 group 2 { c2.t0
 c1.t26 
 c2.t0 }
    packet z id 49949 group 1 { c1.t24
 c2.t23 
 c1.t24 }
    packet G id 61383 group 3 { c2.t25
 c0.t22 
 c2.t25 }
    packet kP id 29960 group 1 { c1.t16
 c1.t23 
 c1.t16 }
    packet w id 36032 group 2 { c2.t7
 c0.t9 
 c2.t7 }
  } omit {
    c2.t17
    c2.t3
    c1.t6
    c0.t6
    c0.t20
    c1.t13
    c2.t13
    c1.t10
    c2.t11
    c0.t26
    c0.t14
    c2.t14
    c0.t13
    c0.t25
    c1.t19
    c2.t28
    c0.t16
    c1.t2
    c1.t12
    c2.t9
    c2.t12
    c1.t27
    c2.t24
    c0.t24
    c1.t9
    c0.t18
    c0.t30
    c0.t29
    c1.t8
    c2.t18
    c1.t5
    c1.t3
    c1.t17
    c2.t16
    c1.t29
    c1.t7
    c0.t19
    c2.t30
    c0.t4
    c0.t23
    c2.t22
    c1.t4
    c2.t21
    c2.t1
  }
}
