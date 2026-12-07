dictionary constant K_Y_0 = "s0"
enum Eq90 { cZ9q_q0, cZa1 }
struct SY9XX0 { mcZ9qq0: U8, mXqYYbb1: Eq90 }
array Aabcq0 = [4] U8
type Tq___0 = SY9XX0
dictionary constant K_1 = -1
enum EZq1 { c__b0 }
struct S0990_c1 { mqa_qZ0: [3] U16 }
array AY1 = [3] EZq1
type Tq0cZba1 = AY1
dictionary constant KY2 = 2
enum Eqbqa2 { cq0 }
struct Sc92 { mX0: Eqbqa2, mqYc1: U8, mZZc2: Eqbqa2 }
array AY2 = [4] Sc92
type T0X2 = Eqbqa2
passive component C {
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
  product send port productSendOut
  sync product recv port productRecvIn
  sync command Ca_q0(a: Sc92) opcode 84396
  event Eva_q0(a: Sc92) severity activity low id 73304 format "{}"
  telemetry TlcaZ0Z0: Sc92 id 66458
  product record RZqY0aq0: Sc92 id 83138
  product container Coa0 id 31148
  param PY0Y0: U32 id 33848 set opcode 200000 save opcode 200001
  sync command CZcZcZ1(a: Eq90) opcode 78074
  event EvqYY1(a: Eq90) severity activity low id 13445 format "{}"
  telemetry Tlbaqc1: Eq90 id 35560
  product record R9XY1: Eq90 id 94413
  product container CoZc1 id 39465
  param P_bbqZZ1: U32 id 68306 set opcode 200002 save opcode 200003
  sync command C0c2(a: EZq1) opcode 89257
  event EvZ2(a: EZq1) severity activity low id 81282 format "{}"
  telemetry TlXq0YXb2: EZq1 id 56518
  product record R92: EZq1 id 93798
  product container CoZq2 id 57337
  param PYZ2: U32 id 39714 set opcode 200004 save opcode 200005
}
instance ibqZqc_0: C base id 2327000000
instance i9Y01: C base id 1677400000
instance i_Y_2: C base id 145800000
deployment topology T {
  instance ibqZqc_0
  instance i9Y01
  instance i_Y_2
  telemetry packets PScXa00 {
    packet Pk9_aqb0 id 39306 group 5 { i_Y_2.Tlbaqc1
 i_Y_2.TlXq0YXb2
 }
    packet PkY91 id 31332 group 7 { ibqZqc_0.TlcaZ0Z0
 ibqZqc_0.TlcaZ0Z0
 ibqZqc_0.TlXq0YXb2
 i9Y01.Tlbaqc1
 i9Y01.TlXq0YXb2
 }
    packet PkZ2 id 2601 group 3 { ibqZqc_0.Tlbaqc1
 i9Y01.TlcaZ0Z0
 i9Y01.Tlbaqc1
 i_Y_2.Tlbaqc1
 }
  } omit { i_Y_2.TlcaZ0Z0
 }
  telemetry packets PSb91 {
  } omit { ibqZqc_0.TlcaZ0Z0
 ibqZqc_0.Tlbaqc1
 ibqZqc_0.TlXq0YXb2
 i9Y01.TlcaZ0Z0
 i9Y01.Tlbaqc1
 i9Y01.TlXq0YXb2
 i_Y_2.TlcaZ0Z0
 i_Y_2.Tlbaqc1
 i_Y_2.TlXq0YXb2
 }
  telemetry packets PSYq2 {
    packet PkXZ_0 id 51070 group 1 { ibqZqc_0.TlcaZ0Z0
 ibqZqc_0.Tlbaqc1
 ibqZqc_0.TlXq0YXb2
 i9Y01.TlcaZ0Z0
 i9Y01.Tlbaqc1
 i9Y01.TlXq0YXb2
 i_Y_2.TlXq0YXb2
 }
    packet Pk9a1 id 39861 group 6 { ibqZqc_0.TlXq0YXb2
 }
    packet Pkq2 id 47295 group 2 { i_Y_2.Tlbaqc1
 }
  } omit { i_Y_2.TlcaZ0Z0
 }
}
