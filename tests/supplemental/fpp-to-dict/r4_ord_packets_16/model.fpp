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

  sync command c0 opcode 1015
  event e0 severity command id 15 format "e"
  telemetry t0: U32 id 15
  param p0: U32 default 0 id 15 set opcode 5030 save opcode 5031
  product record r0: U32 id 15
  product container k0 id 15
  sync command c1 opcode 1058
  event e1 severity diagnostic id 58 format "e"
  telemetry t1: U32 id 58
  param p1: U32 default 1 id 58 set opcode 5116 save opcode 5117
  product record r1: U32 id 58
  product container k1 id 58
  sync command c2 opcode 1010
  event e2 severity fatal id 10 format "e"
  telemetry t2: U32 id 10
  param p2: U32 default 2 id 10 set opcode 5020 save opcode 5021
  product record r2: U32 id 10
  product container k2 id 10
  sync command c3 opcode 1063
  event e3 severity warning high id 63 format "e"
  telemetry t3: U32 id 63
  param p3: U32 default 3 id 63 set opcode 5126 save opcode 5127
  product record r3: U32 id 63
  product container k3 id 63
  sync command c4 opcode 1002
  event e4 severity warning low id 2 format "e"
  telemetry t4: U32 id 2
  param p4: U32 default 4 id 2 set opcode 5004 save opcode 5005
  product record r4: U32 id 2
  product container k4 id 2
  sync command c5 opcode 1018
  event e5 severity warning low id 18 format "e"
  telemetry t5: U32 id 18
  param p5: U32 default 5 id 18 set opcode 5036 save opcode 5037
  product record r5: U32 id 18
  product container k5 id 18
  sync command c6 opcode 1029
  event e6 severity warning high id 29 format "e"
  telemetry t6: U32 id 29
  param p6: U32 default 6 id 29 set opcode 5058 save opcode 5059
  product record r6: U32 id 29
  product container k6 id 29
  sync command c7 opcode 1051
  event e7 severity warning high id 51 format "e"
  telemetry t7: U32 id 51
  param p7: U32 default 7 id 51 set opcode 5102 save opcode 5103
  product record r7: U32 id 51
  product container k7 id 51
  sync command c8 opcode 1047
  event e8 severity warning low id 47 format "e"
  telemetry t8: U32 id 47
  param p8: U32 default 8 id 47 set opcode 5094 save opcode 5095
  product record r8: U32 id 47
  product container k8 id 47
  sync command c9 opcode 1067
  event e9 severity warning low id 67 format "e"
  telemetry t9: U32 id 67
  param p9: U32 default 9 id 67 set opcode 5134 save opcode 5135
  product record r9: U32 id 67
  product container k9 id 67
  sync command c10 opcode 1034
  event e10 severity activity high id 34 format "e"
  telemetry t10: U32 id 34
  param p10: U32 default 10 id 34 set opcode 5068 save opcode 5069
  product record r10: U32 id 34
  product container k10 id 34
  sync command c11 opcode 1062
  event e11 severity activity low id 62 format "e"
  telemetry t11: U32 id 62
  param p11: U32 default 11 id 62 set opcode 5124 save opcode 5125
  product record r11: U32 id 62
  product container k11 id 62
  sync command c12 opcode 1042
  event e12 severity command id 42 format "e"
  telemetry t12: U32 id 42
  param p12: U32 default 12 id 42 set opcode 5084 save opcode 5085
  product record r12: U32 id 42
  product container k12 id 42
  sync command c13 opcode 1041
  event e13 severity activity high id 41 format "e"
  telemetry t13: U32 id 41
  param p13: U32 default 13 id 41 set opcode 5082 save opcode 5083
  product record r13: U32 id 41
  product container k13 id 41
  sync command c14 opcode 1025
  event e14 severity warning high id 25 format "e"
  telemetry t14: U32 id 25
  param p14: U32 default 14 id 25 set opcode 5050 save opcode 5051
  product record r14: U32 id 25
  product container k14 id 25
  sync command c15 opcode 1038
  event e15 severity activity high id 38 format "e"
  telemetry t15: U32 id 38
  param p15: U32 default 15 id 38 set opcode 5076 save opcode 5077
  product record r15: U32 id 38
  product container k15 id 38
}
instance c0: C base id 3400000 queue size 10
instance c1: C base id 700000 queue size 10
instance c2: C base id 1500000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets sfbLtByHwiUm {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets Ca {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets N {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets bg {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets Ab {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets OUB {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets Xd {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets Y {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets L {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets Ql {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets nVx {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
  telemetry packets WxK {
    packet bFtKsheWYtVF id 18506 group 4 { c2.t13
 c2.t2 
 c2.t13 }
    packet I id 52389 group 1 { c2.t2
 c1.t5 
 c2.t2 }
    packet EnLCG id 31134 group 0 { c1.t8
 c1.t10 
 c1.t8 }
    packet F id 16499 group 2 { c2.t0
 c1.t7 
 c2.t0 }
    packet fWO id 17200 group 0 { c2.t12
 c0.t4 
 c2.t12 }
    packet gUQud id 52906 group 3 { c1.t1
 c2.t15 
 c1.t1 }
    packet fZ id 56733 group 0 { c0.t5
 c0.t7 
 c0.t5 }
    packet UW id 29474 group 1 { c2.t5
 c1.t8 
 c2.t5 }
    packet G id 51844 group 4 { c1.t5
 c2.t10 
 c1.t5 }
    packet Ik id 24196 group 1 { c2.t10
 c1.t15 
 c2.t10 }
    packet zs id 47489 group 1 { c1.t2
 c0.t14 
 c1.t2 }
    packet eo id 65021 group 4 { c2.t7
 c1.t4 
 c2.t7 }
    packet D id 22825 group 4 { c1.t14
 c0.t11 
 c1.t14 }
    packet O id 53479 group 2 { c1.t13
 c0.t2 
 c1.t13 }
    packet o id 27355 group 4 { c0.t10
 c2.t0 
 c0.t10 }
    packet zM id 55914 group 0 { c1.t10
 c1.t2 
 c1.t10 }
  } omit {
    c2.t4
    c1.t3
    c2.t9
    c1.t12
    c1.t6
    c1.t11
    c0.t1
    c0.t13
    c0.t12
    c0.t8
    c0.t6
    c2.t11
    c2.t3
    c2.t1
    c2.t6
    c0.t15
    c1.t0
    c0.t9
    c2.t14
    c0.t3
    c2.t8
    c1.t9
    c0.t0
  }
}
