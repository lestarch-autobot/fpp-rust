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

  sync command c0 opcode 1004
  event e0 severity activity high id 4 format "e"
  telemetry t0: U32 id 4
  param p0: U32 default 0 id 4 set opcode 5008 save opcode 5009
  product record r0: U32 id 4
  product container k0 id 4
  sync command c1 opcode 1017
  event e1 severity fatal id 17 format "e"
  telemetry t1: U32 id 17
  param p1: U32 default 1 id 17 set opcode 5034 save opcode 5035
  product record r1: U32 id 17
  product container k1 id 17
  sync command c2 opcode 1033
  event e2 severity warning high id 33 format "e"
  telemetry t2: U32 id 33
  param p2: U32 default 2 id 33 set opcode 5066 save opcode 5067
  product record r2: U32 id 33
  product container k2 id 33
  sync command c3 opcode 1089
  event e3 severity command id 89 format "e"
  telemetry t3: U32 id 89
  param p3: U32 default 3 id 89 set opcode 5178 save opcode 5179
  product record r3: U32 id 89
  product container k3 id 89
  sync command c4 opcode 1021
  event e4 severity activity high id 21 format "e"
  telemetry t4: U32 id 21
  param p4: U32 default 4 id 21 set opcode 5042 save opcode 5043
  product record r4: U32 id 21
  product container k4 id 21
  sync command c5 opcode 1030
  event e5 severity activity high id 30 format "e"
  telemetry t5: U32 id 30
  param p5: U32 default 5 id 30 set opcode 5060 save opcode 5061
  product record r5: U32 id 30
  product container k5 id 30
  sync command c6 opcode 1128
  event e6 severity fatal id 128 format "e"
  telemetry t6: U32 id 128
  param p6: U32 default 6 id 128 set opcode 5256 save opcode 5257
  product record r6: U32 id 128
  product container k6 id 128
  sync command c7 opcode 1056
  event e7 severity fatal id 56 format "e"
  telemetry t7: U32 id 56
  param p7: U32 default 7 id 56 set opcode 5112 save opcode 5113
  product record r7: U32 id 56
  product container k7 id 56
  sync command c8 opcode 1086
  event e8 severity activity high id 86 format "e"
  telemetry t8: U32 id 86
  param p8: U32 default 8 id 86 set opcode 5172 save opcode 5173
  product record r8: U32 id 86
  product container k8 id 86
  sync command c9 opcode 1096
  event e9 severity warning low id 96 format "e"
  telemetry t9: U32 id 96
  param p9: U32 default 9 id 96 set opcode 5192 save opcode 5193
  product record r9: U32 id 96
  product container k9 id 96
  sync command c10 opcode 1081
  event e10 severity activity low id 81 format "e"
  telemetry t10: U32 id 81
  param p10: U32 default 10 id 81 set opcode 5162 save opcode 5163
  product record r10: U32 id 81
  product container k10 id 81
  sync command c11 opcode 1009
  event e11 severity activity high id 9 format "e"
  telemetry t11: U32 id 9
  param p11: U32 default 11 id 9 set opcode 5018 save opcode 5019
  product record r11: U32 id 9
  product container k11 id 9
  sync command c12 opcode 1039
  event e12 severity activity high id 39 format "e"
  telemetry t12: U32 id 39
  param p12: U32 default 12 id 39 set opcode 5078 save opcode 5079
  product record r12: U32 id 39
  product container k12 id 39
  sync command c13 opcode 1075
  event e13 severity warning high id 75 format "e"
  telemetry t13: U32 id 75
  param p13: U32 default 13 id 75 set opcode 5150 save opcode 5151
  product record r13: U32 id 75
  product container k13 id 75
  sync command c14 opcode 1023
  event e14 severity warning high id 23 format "e"
  telemetry t14: U32 id 23
  param p14: U32 default 14 id 23 set opcode 5046 save opcode 5047
  product record r14: U32 id 23
  product container k14 id 23
  sync command c15 opcode 1029
  event e15 severity warning high id 29 format "e"
  telemetry t15: U32 id 29
  param p15: U32 default 15 id 29 set opcode 5058 save opcode 5059
  product record r15: U32 id 29
  product container k15 id 29
  sync command c16 opcode 1064
  event e16 severity activity low id 64 format "e"
  telemetry t16: U32 id 64
  param p16: U32 default 16 id 64 set opcode 5128 save opcode 5129
  product record r16: U32 id 64
  product container k16 id 64
  sync command c17 opcode 1102
  event e17 severity diagnostic id 102 format "e"
  telemetry t17: U32 id 102
  param p17: U32 default 17 id 102 set opcode 5204 save opcode 5205
  product record r17: U32 id 102
  product container k17 id 102
  sync command c18 opcode 1008
  event e18 severity fatal id 8 format "e"
  telemetry t18: U32 id 8
  param p18: U32 default 18 id 8 set opcode 5016 save opcode 5017
  product record r18: U32 id 8
  product container k18 id 8
  sync command c19 opcode 1012
  event e19 severity diagnostic id 12 format "e"
  telemetry t19: U32 id 12
  param p19: U32 default 19 id 12 set opcode 5024 save opcode 5025
  product record r19: U32 id 12
  product container k19 id 12
  sync command c20 opcode 1121
  event e20 severity activity high id 121 format "e"
  telemetry t20: U32 id 121
  param p20: U32 default 20 id 121 set opcode 5242 save opcode 5243
  product record r20: U32 id 121
  product container k20 id 121
  sync command c21 opcode 1002
  event e21 severity warning high id 2 format "e"
  telemetry t21: U32 id 2
  param p21: U32 default 21 id 2 set opcode 5004 save opcode 5005
  product record r21: U32 id 2
  product container k21 id 2
  sync command c22 opcode 1114
  event e22 severity warning high id 114 format "e"
  telemetry t22: U32 id 114
  param p22: U32 default 22 id 114 set opcode 5228 save opcode 5229
  product record r22: U32 id 114
  product container k22 id 114
  sync command c23 opcode 1031
  event e23 severity fatal id 31 format "e"
  telemetry t23: U32 id 31
  param p23: U32 default 23 id 31 set opcode 5062 save opcode 5063
  product record r23: U32 id 31
  product container k23 id 31
  sync command c24 opcode 1040
  event e24 severity activity low id 40 format "e"
  telemetry t24: U32 id 40
  param p24: U32 default 24 id 40 set opcode 5080 save opcode 5081
  product record r24: U32 id 40
  product container k24 id 40
  sync command c25 opcode 1046
  event e25 severity diagnostic id 46 format "e"
  telemetry t25: U32 id 46
  param p25: U32 default 25 id 46 set opcode 5092 save opcode 5093
  product record r25: U32 id 46
  product container k25 id 46
  sync command c26 opcode 1091
  event e26 severity command id 91 format "e"
  telemetry t26: U32 id 91
  param p26: U32 default 26 id 91 set opcode 5182 save opcode 5183
  product record r26: U32 id 91
  product container k26 id 91
  sync command c27 opcode 1082
  event e27 severity warning high id 82 format "e"
  telemetry t27: U32 id 82
  param p27: U32 default 27 id 82 set opcode 5164 save opcode 5165
  product record r27: U32 id 82
  product container k27 id 82
  sync command c28 opcode 1119
  event e28 severity activity low id 119 format "e"
  telemetry t28: U32 id 119
  param p28: U32 default 28 id 119 set opcode 5238 save opcode 5239
  product record r28: U32 id 119
  product container k28 id 119
  sync command c29 opcode 1044
  event e29 severity warning low id 44 format "e"
  telemetry t29: U32 id 44
  param p29: U32 default 29 id 44 set opcode 5088 save opcode 5089
  product record r29: U32 id 44
  product container k29 id 44
  sync command c30 opcode 1115
  event e30 severity activity low id 115 format "e"
  telemetry t30: U32 id 115
  param p30: U32 default 30 id 115 set opcode 5230 save opcode 5231
  product record r30: U32 id 115
  product container k30 id 115
  sync command c31 opcode 1078
  event e31 severity command id 78 format "e"
  telemetry t31: U32 id 78
  param p31: U32 default 31 id 78 set opcode 5156 save opcode 5157
  product record r31: U32 id 78
  product container k31 id 78
}
instance c0: C base id 500000 queue size 10
instance c1: C base id 4200000 queue size 10
instance c2: C base id 2500000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets q {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets bm {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets z {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets KaPZq {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets wTl_b {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets Re {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets ag {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets wB {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets WgzGLtrTeDBq {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets uKa {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets TcPmN {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
  telemetry packets ENW {
    packet oQ id 21289 group 1 { c2.t26
 c0.t26 
 c2.t26 }
    packet DhJmsDYnvpqV id 52976 group 1 { c0.t26
 c1.t12 
 c0.t26 }
    packet o id 10402 group 4 { c0.t21
 c2.t17 
 c0.t21 }
    packet Ju id 21088 group 4 { c2.t14
 c0.t2 
 c2.t14 }
    packet H id 21969 group 0 { c1.t27
 c1.t16 
 c1.t27 }
    packet Sf id 23250 group 1 { c2.t18
 c1.t7 
 c2.t18 }
    packet Wm id 16961 group 1 { c1.t13
 c0.t25 
 c1.t13 }
    packet b id 53608 group 4 { c0.t20
 c2.t1 
 c0.t20 }
    packet wA id 58567 group 1 { c1.t12
 c1.t17 
 c1.t12 }
    packet gXBGneEQcSyC id 50473 group 2 { c2.t12
 c0.t10 
 c2.t12 }
    packet cm id 23970 group 4 { c1.t10
 c2.t28 
 c1.t10 }
    packet XtkWN id 24394 group 0 { c0.t11
 c1.t24 
 c0.t11 }
    packet Di id 37441 group 4 { c0.t5
 c1.t28 
 c0.t5 }
    packet FCSrXxftcRqQ id 19821 group 0 { c2.t21
 c1.t25 
 c2.t21 }
    packet F id 57732 group 0 { c2.t0
 c2.t14 
 c2.t0 }
    packet f id 3155 group 4 { c2.t17
 c1.t10 
 c2.t17 }
    packet nn id 15506 group 1 { c2.t31
 c0.t13 
 c2.t31 }
    packet ctdCw id 23315 group 1 { c0.t13
 c1.t22 
 c0.t13 }
    packet a id 35082 group 0 { c2.t29
 c2.t7 
 c2.t29 }
    packet Q id 43780 group 1 { c0.t14
 c1.t30 
 c0.t14 }
    packet m id 15730 group 0 { c2.t2
 c2.t15 
 c2.t2 }
    packet E id 18899 group 3 { c0.t7
 c0.t24 
 c0.t7 }
    packet e id 45282 group 2 { c0.t2
 c1.t11 
 c0.t2 }
    packet fM id 63494 group 0 { c1.t3
 c1.t21 
 c1.t3 }
    packet y id 18099 group 2 { c1.t22
 c0.t30 
 c1.t22 }
    packet OCx id 56234 group 3 { c2.t16
 c2.t3 
 c2.t16 }
    packet Z id 12080 group 4 { c2.t13
 c2.t9 
 c2.t13 }
    packet DtTbBtunmWCB id 46999 group 1 { c2.t22
 c0.t4 
 c2.t22 }
    packet RC id 53852 group 3 { c1.t31
 c2.t18 
 c1.t31 }
    packet I id 13419 group 1 { c1.t16
 c0.t5 
 c1.t16 }
    packet UUtQO id 29016 group 0 { c1.t23
 c0.t14 
 c1.t23 }
    packet Qce id 18503 group 2 { c2.t7
 c2.t13 
 c2.t7 }
  } omit {
    c1.t14
    c2.t10
    c0.t12
    c1.t29
    c2.t25
    c1.t8
    c0.t22
    c0.t9
    c0.t16
    c1.t18
    c0.t1
    c1.t26
    c2.t23
    c0.t23
    c1.t1
    c2.t5
    c0.t8
    c0.t18
    c2.t30
    c1.t4
    c2.t11
    c1.t20
    c1.t19
    c2.t8
    c0.t31
    c0.t29
    c0.t6
    c2.t27
    c2.t24
    c0.t0
    c1.t5
    c2.t20
    c1.t0
    c0.t17
    c1.t15
    c0.t3
    c0.t15
    c2.t4
    c1.t6
    c0.t27
    c0.t19
    c2.t19
    c1.t2
    c2.t6
    c1.t9
    c0.t28
  }
}
