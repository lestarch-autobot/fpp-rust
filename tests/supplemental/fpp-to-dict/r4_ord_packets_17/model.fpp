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

  sync command c0 opcode 1060
  event e0 severity warning high id 60 format "e"
  telemetry t0: U32 id 60
  param p0: U32 default 0 id 60 set opcode 5120 save opcode 5121
  product record r0: U32 id 60
  product container k0 id 60
  sync command c1 opcode 1006
  event e1 severity activity high id 6 format "e"
  telemetry t1: U32 id 6
  param p1: U32 default 1 id 6 set opcode 5012 save opcode 5013
  product record r1: U32 id 6
  product container k1 id 6
  sync command c2 opcode 1025
  event e2 severity activity low id 25 format "e"
  telemetry t2: U32 id 25
  param p2: U32 default 2 id 25 set opcode 5050 save opcode 5051
  product record r2: U32 id 25
  product container k2 id 25
  sync command c3 opcode 1039
  event e3 severity activity high id 39 format "e"
  telemetry t3: U32 id 39
  param p3: U32 default 3 id 39 set opcode 5078 save opcode 5079
  product record r3: U32 id 39
  product container k3 id 39
  sync command c4 opcode 1033
  event e4 severity warning low id 33 format "e"
  telemetry t4: U32 id 33
  param p4: U32 default 4 id 33 set opcode 5066 save opcode 5067
  product record r4: U32 id 33
  product container k4 id 33
  sync command c5 opcode 1009
  event e5 severity fatal id 9 format "e"
  telemetry t5: U32 id 9
  param p5: U32 default 5 id 9 set opcode 5018 save opcode 5019
  product record r5: U32 id 9
  product container k5 id 9
  sync command c6 opcode 1062
  event e6 severity command id 62 format "e"
  telemetry t6: U32 id 62
  param p6: U32 default 6 id 62 set opcode 5124 save opcode 5125
  product record r6: U32 id 62
  product container k6 id 62
  sync command c7 opcode 1002
  event e7 severity warning low id 2 format "e"
  telemetry t7: U32 id 2
  param p7: U32 default 7 id 2 set opcode 5004 save opcode 5005
  product record r7: U32 id 2
  product container k7 id 2
  sync command c8 opcode 1067
  event e8 severity command id 67 format "e"
  telemetry t8: U32 id 67
  param p8: U32 default 8 id 67 set opcode 5134 save opcode 5135
  product record r8: U32 id 67
  product container k8 id 67
  sync command c9 opcode 1017
  event e9 severity warning low id 17 format "e"
  telemetry t9: U32 id 17
  param p9: U32 default 9 id 17 set opcode 5034 save opcode 5035
  product record r9: U32 id 17
  product container k9 id 17
  sync command c10 opcode 1051
  event e10 severity command id 51 format "e"
  telemetry t10: U32 id 51
  param p10: U32 default 10 id 51 set opcode 5102 save opcode 5103
  product record r10: U32 id 51
  product container k10 id 51
  sync command c11 opcode 1069
  event e11 severity activity high id 69 format "e"
  telemetry t11: U32 id 69
  param p11: U32 default 11 id 69 set opcode 5138 save opcode 5139
  product record r11: U32 id 69
  product container k11 id 69
  sync command c12 opcode 1050
  event e12 severity activity low id 50 format "e"
  telemetry t12: U32 id 50
  param p12: U32 default 12 id 50 set opcode 5100 save opcode 5101
  product record r12: U32 id 50
  product container k12 id 50
  sync command c13 opcode 1011
  event e13 severity diagnostic id 11 format "e"
  telemetry t13: U32 id 11
  param p13: U32 default 13 id 11 set opcode 5022 save opcode 5023
  product record r13: U32 id 11
  product container k13 id 11
  sync command c14 opcode 1012
  event e14 severity activity high id 12 format "e"
  telemetry t14: U32 id 12
  param p14: U32 default 14 id 12 set opcode 5024 save opcode 5025
  product record r14: U32 id 12
  product container k14 id 12
  sync command c15 opcode 1016
  event e15 severity warning high id 16 format "e"
  telemetry t15: U32 id 16
  param p15: U32 default 15 id 16 set opcode 5032 save opcode 5033
  product record r15: U32 id 16
  product container k15 id 16
  sync command c16 opcode 1070
  event e16 severity warning low id 70 format "e"
  telemetry t16: U32 id 70
  param p16: U32 default 16 id 70 set opcode 5140 save opcode 5141
  product record r16: U32 id 70
  product container k16 id 70
}
instance c0: C base id 1900000 queue size 10
instance c1: C base id 1600000 queue size 10
instance c2: C base id 4200000 queue size 10
deployment topology T { instance c0
 instance c1
 instance c2
  telemetry packets yLlnk {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets k {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets RfTWj {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets TsUXaCDUOhbH {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets F {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets CRtFf {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets WqNkR {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets te {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets PxQ {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets n {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets vV {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
  telemetry packets t {
    packet DvWvndrgHQSa id 58858 group 2 { c2.t3
 c1.t2 
 c2.t3 }
    packet h id 12245 group 3 { c1.t2
 c2.t5 
 c1.t2 }
    packet Tt id 13829 group 0 { c2.t14
 c0.t1 
 c2.t14 }
    packet nXg id 1377 group 4 { c1.t12
 c2.t9 
 c1.t12 }
    packet dV id 25177 group 1 { c1.t6
 c1.t3 
 c1.t6 }
    packet dmI id 23429 group 1 { c1.t5
 c0.t3 
 c1.t5 }
    packet rw id 58901 group 1 { c1.t4
 c0.t15 
 c1.t4 }
    packet IL id 60769 group 1 { c0.t12
 c1.t8 
 c0.t12 }
    packet AzaHWvfWVYcO id 58400 group 3 { c2.t5
 c1.t4 
 c2.t5 }
    packet suuhv id 17978 group 4 { c0.t8
 c1.t0 
 c0.t8 }
    packet I id 62249 group 2 { c1.t10
 c2.t7 
 c1.t10 }
    packet pF_sChqpeRAt id 59350 group 4 { c0.t9
 c0.t2 
 c0.t9 }
    packet mExin id 1585 group 3 { c2.t12
 c2.t16 
 c2.t12 }
    packet YKj id 38566 group 4 { c1.t0
 c2.t11 
 c1.t0 }
    packet sfBCHyXHMWjQ id 34527 group 1 { c1.t16
 c0.t4 
 c1.t16 }
    packet jkL id 24123 group 2 { c0.t1
 c1.t6 
 c0.t1 }
    packet uFZ id 1073 group 1 { c0.t13
 c0.t9 
 c0.t13 }
  } omit {
    c2.t15
    c0.t0
    c0.t11
    c2.t4
    c0.t7
    c0.t6
    c1.t7
    c1.t11
    c1.t15
    c2.t10
    c1.t9
    c2.t8
    c2.t1
    c1.t14
    c1.t1
    c0.t10
    c2.t2
    c0.t16
    c0.t14
    c2.t6
    c2.t13
    c0.t5
    c2.t0
    c1.t13
  }
}
