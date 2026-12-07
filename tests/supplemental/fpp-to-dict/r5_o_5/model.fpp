dictionary constant KXaX990 = 0
enum Eqb0 { cZqZ0Y0, c9qa_9c1, c9X_a02, cq9X3 }
struct SXqbZaa0 { m0Z_Z0: U8, m9qqZ01: [3] U16, mX2: F32, mqcb9Y3: U8, mbba0aY4: F32 }
array AX0Ya_90 = [3] U8
type T9Zb0 = AX0Ya_90
dictionary constant KYbc1 = -1
enum Eb001 { ccYY0Z0, c0baY1, cZ_XY2 }
struct S91 { m9Xq0: Eb001 }
array AbcYbZ91 = [1] U8
type T9bc91 = U32
dictionary constant Kcac02 = "s2"
enum E_Xb02 { cX90X90, ca_qZ_a1, cYcXaYb2, cY3 }
struct S_2 { mc_qYca0: [3] U16, mq1: F32, m0cq9a2: E_Xb02 }
array A9XYY2 = [2] S_2
type TZ0a02 = U32
dictionary constant Kq_3 = "s3"
enum E_3 { cb_Y90, caZq_1 }
struct SX_a9X03 { mc0: F32, mqcZ1: E_3, mYb2: E_3 }
array A09_qa3 = [5] SX_a9X03
type TY3 = E_3
dictionary constant KXbabc4 = -4
enum Eqa0Y4 { cXYZq90, cZZZ1 }
struct S9XZX4 { mXq00: F32 }
array AX__c4 = [5] Eqa0Y4
type Tqqq_cc4 = U32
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
  sync command Cab_baX0(a: Eqa0Y4) opcode 42039
  event Evq_0(a: Eqa0Y4) severity activity low id 19311 format "{}"
  telemetry Tlb00: Eqa0Y4 id 76993
  product record RXc0: Eqa0Y4 id 29323
  product container Cob__9Y90 id 38739
  param P0Zb0: U32 id 36331 set opcode 200000 save opcode 200001
  sync command CZaaaYq1(a: AbcYbZ91) opcode 5130
  event Ev0_Z1(a: AbcYbZ91) severity activity low id 16387 format "{}"
  telemetry TlbbZq1: AbcYbZ91 id 49551
  product record RbYXq1: AbcYbZ91 id 74183
  product container Co0ZYc91 id 73984
  param PYX1: U32 id 14121 set opcode 200002 save opcode 200003
  sync command CbYb2(a: A9XYY2) opcode 53294
  event EvbqZX2(a: A9XYY2) severity activity low id 44683 format "{}"
  telemetry TlYaZc2: A9XYY2 id 10047
  product record RqYX2: A9XYY2 id 10715
  product container Cob9q2 id 70032
  param PqbXXa2: U32 id 5997 set opcode 200004 save opcode 200005
  sync command CbY9b3(a: A9XYY2) opcode 9594
  event EvbaaYZ03(a: A9XYY2) severity activity low id 15033 format "{}"
  telemetry Tlcb9Z3: A9XYY2 id 74814
  product record R93: A9XYY2 id 34961
  product container CoccccZY3 id 14984
  param P93: U32 id 38763 set opcode 200006 save opcode 200007
  sync command CcXc4(a: Eqa0Y4) opcode 49838
  event EvaZq9X4(a: Eqa0Y4) severity activity low id 80634 format "{}"
  telemetry TlY_4: Eqa0Y4 id 72126
  product record RcaXYb4: Eqa0Y4 id 47828
  product container Co0_9Y904 id 60001
  param P0a_Zc4: U32 id 1623 set opcode 200008 save opcode 200009
}
instance i0a_0: C base id 2051000000
instance iaaZqc1: C base id 3657400000
instance iccYY_2: C base id 2657800000
instance i_cqbX3: C base id 3771200000
instance iac9Z4: C base id 1796600000
deployment topology T {
  instance i0a_0
  instance iaaZqc1
  instance iccYY_2
  instance i_cqbX3
  instance iac9Z4
  telemetry packets PSXXZ00X0 {
    packet PkX___0 id 13244 group 2 { i0a_0.TlY_4
 iccYY_2.TlY_4
 i_cqbX3.TlY_4
 iac9Z4.Tlcb9Z3
 iac9Z4.TlY_4
 }
    packet Pk0cq1 id 35065 group 7 { i0a_0.TlY_4
 iaaZqc1.TlYaZc2
 i_cqbX3.TlbbZq1
 iac9Z4.TlYaZc2
 }
    packet Pkb_2 id 10973 group 9 { i0a_0.Tlcb9Z3
 iaaZqc1.TlbbZq1
 iaaZqc1.TlY_4
 iccYY_2.Tlb00
 iac9Z4.TlbbZq1
 }
    packet Pk_bYYX3 id 18235 group 6 { i0a_0.Tlb00
 iccYY_2.Tlcb9Z3
 i_cqbX3.TlYaZc2
 iac9Z4.Tlb00
 }
    packet Pk9aX90q4 id 10748 group 0 { i0a_0.TlbbZq1
 iaaZqc1.Tlb00
 i_cqbX3.Tlb00
 i_cqbX3.Tlcb9Z3
 }
  } omit { i0a_0.TlYaZc2
 iaaZqc1.Tlcb9Z3
 iccYY_2.TlbbZq1
 iccYY_2.TlYaZc2
 }
  telemetry packets PSq1 {
    packet Pkq0b0 id 52350 group 6 { i0a_0.TlbbZq1
 i0a_0.TlYaZc2
 iaaZqc1.TlYaZc2
 iccYY_2.Tlb00
 iccYY_2.TlYaZc2
 iccYY_2.Tlcb9Z3
 iccYY_2.TlY_4
 i_cqbX3.Tlb00
 i_cqbX3.TlbbZq1
 i_cqbX3.TlbbZq1
 iac9Z4.TlbbZq1
 }
  } omit { i0a_0.Tlb00
 i0a_0.Tlcb9Z3
 i0a_0.TlY_4
 iaaZqc1.Tlb00
 iaaZqc1.TlbbZq1
 iaaZqc1.Tlcb9Z3
 iaaZqc1.TlY_4
 iccYY_2.TlbbZq1
 i_cqbX3.TlYaZc2
 i_cqbX3.Tlcb9Z3
 i_cqbX3.TlY_4
 iac9Z4.Tlb00
 iac9Z4.TlYaZc2
 iac9Z4.Tlcb9Z3
 iac9Z4.TlY_4
 }
  telemetry packets PSX9aY2 {
    packet PkY_90 id 52077 group 4 { i_cqbX3.Tlcb9Z3
 }
    packet Pk0Y1 id 35423 group 7 { iac9Z4.Tlb00
 iac9Z4.TlY_4
 }
    packet Pk092 id 23350 group 0 { iaaZqc1.Tlcb9Z3
 iac9Z4.TlYaZc2
 }
    packet Pk9bq3 id 9622 group 6 { i0a_0.TlY_4
 iaaZqc1.TlY_4
 iccYY_2.TlbbZq1
 iccYY_2.Tlcb9Z3
 iac9Z4.Tlcb9Z3
 }
    packet PkZ4 id 1327 group 1 { i0a_0.Tlb00
 i0a_0.Tlcb9Z3
 iaaZqc1.Tlb00
 iccYY_2.Tlb00
 iccYY_2.TlbbZq1
 iccYY_2.TlYaZc2
 iccYY_2.TlY_4
 }
  } omit { i0a_0.TlbbZq1
 i0a_0.TlYaZc2
 iaaZqc1.TlbbZq1
 iaaZqc1.TlYaZc2
 i_cqbX3.Tlb00
 i_cqbX3.TlbbZq1
 i_cqbX3.TlYaZc2
 i_cqbX3.TlY_4
 iac9Z4.TlbbZq1
 }
  telemetry packets PS0ac9cb3 {
    packet PkXbXY0 id 57760 group 1 { iaaZqc1.Tlb00
 iccYY_2.TlY_4
 }
    packet PkX1 id 47328 group 6 { i0a_0.TlbbZq1
 i0a_0.TlYaZc2
 iaaZqc1.TlYaZc2
 iaaZqc1.TlY_4
 iccYY_2.Tlcb9Z3
 i_cqbX3.TlYaZc2
 i_cqbX3.Tlcb9Z3
 i_cqbX3.TlY_4
 iac9Z4.TlbbZq1
 iac9Z4.Tlcb9Z3
 iac9Z4.TlY_4
 }
    packet Pk0bc2 id 40601 group 0 { i0a_0.Tlb00
 i0a_0.Tlcb9Z3
 i0a_0.Tlcb9Z3
 i0a_0.TlY_4
 iaaZqc1.TlbbZq1
 iccYY_2.Tlb00
 iccYY_2.TlbbZq1
 iccYY_2.TlYaZc2
 i_cqbX3.TlbbZq1
 i_cqbX3.Tlcb9Z3
 iac9Z4.TlYaZc2
 }
  } omit { iaaZqc1.Tlcb9Z3
 i_cqbX3.Tlb00
 iac9Z4.Tlb00
 }
  telemetry packets PSq4 {
  } omit { i0a_0.Tlb00
 i0a_0.TlbbZq1
 i0a_0.TlYaZc2
 i0a_0.Tlcb9Z3
 i0a_0.TlY_4
 iaaZqc1.Tlb00
 iaaZqc1.TlbbZq1
 iaaZqc1.TlYaZc2
 iaaZqc1.Tlcb9Z3
 iaaZqc1.TlY_4
 iccYY_2.Tlb00
 iccYY_2.TlbbZq1
 iccYY_2.TlYaZc2
 iccYY_2.Tlcb9Z3
 iccYY_2.TlY_4
 i_cqbX3.Tlb00
 i_cqbX3.TlbbZq1
 i_cqbX3.TlYaZc2
 i_cqbX3.Tlcb9Z3
 i_cqbX3.TlY_4
 iac9Z4.Tlb00
 iac9Z4.TlbbZq1
 iac9Z4.TlYaZc2
 iac9Z4.Tlcb9Z3
 iac9Z4.TlY_4
 }
}
