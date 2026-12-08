dictionary constant KcY_0 = "s0"
enum EYb0 { cqaZ0, c01 }
struct S_9X0 { mZYq0: U8, mX_Xb1: U8 }
array A00 = [1] U8
type TZ0 = A00
dictionary constant Kcqa901 = "s1"
enum E_0cbba1 { cab90, c_X01 }
struct SX01 { m0_0: E_0cbba1, mX1: E_0cbba1 }
array AY990Zc1 = [4] U8
type TY01 = E_0cbba1
dictionary constant K0X2 = 2
enum E9YaX2 { cYX90 }
struct Sb9Y2 { m_Y0: F32, maZq1: U8 }
array AXb_X0Y2 = [5] Sb9Y2
type Ta2 = U32
dictionary constant K_b_X3 = "s3"
enum E9ZYcb3 { cY0Z0, c9XYZ1 }
struct SY3 { mbYXa0: E9ZYcb3, mcYac01: [3] U16, m__Xa2: F32, maq3: string }
array AZ_3 = [1] SY3
type TbYZ3 = E9ZYcb3
dictionary constant K9a4 = -4
enum EXaY4 { cqZ90900, cb1 }
struct SY9X__4 { mqb09Yq0: F32 }
array AqZ9XZb4 = [1] SY9X__4
type TZ4 = U32
dictionary constant KaYZbb5 = "s5"
enum EXcY5 { cXY_X0, c_bbb1, cZ9__02, cX3 }
struct SY_0cX5 { m0_b0: [3] U16, mZc1: F32, mcZ0ZY92: U8, mcaYb9b3: EXcY5, mq09b9X4: EXcY5, mZXc5: U8 }
array AX5 = [1] EXcY5
type TZc_5 = SY_0cX5
dictionary constant K0qY906 = "s6"
enum EZbq6 { c_cYq0, cZc_1, cq2, cqc3, cZXq4 }
struct SYab6 { mqbb0: EZbq6, mcZZZcY1: U8, ma9bZb2: F32, mq03: [3] U16, mb4: F32, m0XqY_q5: F32, mXYZX6: string }
array AqqX6 = [5] EZbq6
type TbYqX06 = EZbq6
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
  sync command Cc0(a: TZ4) opcode 52458
  event Evqq990(a: TZ4) severity activity low id 77088 format "{}"
  telemetry Tla9X0: TZ4 id 73550
  product record RbX0: TZ4 id 20455
  product container CoZ0 id 40926
  param Pb0: U32 id 62502 set opcode 200000 save opcode 200001
  sync command CY1(a: AY990Zc1) opcode 66360
  event Evcc_cb1(a: AY990Zc1) severity activity low id 1728 format "{}"
  telemetry TlZa9c91: AY990Zc1 id 80578
  product record RcXY01: AY990Zc1 id 67018
  product container Cob_ccY1 id 11973
  param P_9Y_Z1: U32 id 79119 set opcode 200002 save opcode 200003
  sync command Ca_aY2(a: TZc_5) opcode 52516
  event EvaYcbcb2(a: TZc_5) severity activity low id 32937 format "{}"
  telemetry TlaXX9a2: TZc_5 id 47750
  product record R9c0_2: TZc_5 id 8876
  product container Coc9q2 id 99034
  param Pb02: U32 id 8689 set opcode 200004 save opcode 200005
  sync command CY_q3(a: SY_0cX5) opcode 41043
  event EvaXYqqY3(a: SY_0cX5) severity activity low id 24104 format "{}"
  telemetry TlZbXZ3: SY_0cX5 id 52979
  product record Ra3: SY_0cX5 id 60057
  product container CoZ90Zb3 id 33804
  param Pa03: U32 id 19494 set opcode 200006 save opcode 200007
  sync command CqXaXb4(a: Sb9Y2) opcode 37195
  event EvqcY4(a: Sb9Y2) severity activity low id 70805 format "{}"
  telemetry Tl94: Sb9Y2 id 50941
  product record RabXqY4: Sb9Y2 id 82651
  product container Coaaa0c4 id 63368
  param PZX4: U32 id 31241 set opcode 200008 save opcode 200009
  sync command CZY_q_a5(a: E9YaX2) opcode 57448
  event Ev_05(a: E9YaX2) severity activity low id 60102 format "{}"
  telemetry Tl95: E9YaX2 id 81688
  product record RY9YX_5: E9YaX2 id 45535
  product container CocXa5 id 29120
  param P_YZ_5: U32 id 9055 set opcode 200010 save opcode 200011
  sync command CZqXY6(a: SYab6) opcode 53945
  event Ev9ba6(a: SYab6) severity activity low id 90871 format "{}"
  telemetry TlYqYc6: SYab6 id 3660
  product record RZbcqb6: SYab6 id 79142
  product container CoXYX0bZ6 id 83879
  param P06: U32 id 39219 set opcode 200012 save opcode 200013
}
instance iXcbX90: C base id 3897000000
instance ib1: C base id 657400000
instance iYqq2: C base id 2802800000
instance icbcacX3: C base id 3850200000
instance iaqZ4: C base id 3805600000
instance iZqZccX5: C base id 237000000
instance ia6: C base id 2759400000
deployment topology T {
  instance iXcbX90
  instance ib1
  instance iYqq2
  instance icbcacX3
  instance iaqZ4
  instance iZqZccX5
  instance ia6
  telemetry packets PS0bX0 {
    packet PkZ9a9c0 id 45204 group 5 { iXcbX90.Tl95
 ib1.Tla9X0
 ib1.TlZa9c91
 ib1.TlYqYc6
 iYqq2.Tla9X0
 iYqq2.TlZa9c91
 iYqq2.TlaXX9a2
 iYqq2.TlaXX9a2
 iYqq2.TlZbXZ3
 iaqZ4.Tla9X0
 iaqZ4.TlaXX9a2
 iaqZ4.TlYqYc6
 iZqZccX5.TlZa9c91
 iZqZccX5.TlZbXZ3
 iZqZccX5.Tl94
 iZqZccX5.Tl95
 iZqZccX5.TlYqYc6
 ia6.Tla9X0
 }
    packet PkX00bb1 id 33817 group 9 { iXcbX90.Tla9X0
 iXcbX90.TlaXX9a2
 iXcbX90.TlZbXZ3
 iXcbX90.Tl94
 iXcbX90.TlYqYc6
 ib1.TlZbXZ3
 iYqq2.TlYqYc6
 icbcacX3.Tla9X0
 icbcacX3.TlZa9c91
 icbcacX3.TlaXX9a2
 icbcacX3.TlZbXZ3
 icbcacX3.Tl94
 icbcacX3.Tl95
 icbcacX3.TlYqYc6
 icbcacX3.TlYqYc6
 iaqZ4.TlZa9c91
 iaqZ4.TlZbXZ3
 ia6.TlZa9c91
 ia6.TlZbXZ3
 ia6.Tl94
 ia6.Tl95
 }
  } omit { iXcbX90.TlZa9c91
 ib1.TlaXX9a2
 ib1.Tl94
 ib1.Tl95
 iYqq2.Tl94
 iYqq2.Tl95
 iaqZ4.Tl94
 iaqZ4.Tl95
 iZqZccX5.Tla9X0
 iZqZccX5.TlaXX9a2
 ia6.TlaXX9a2
 ia6.TlYqYc6
 }
  telemetry packets PScc1 {
    packet PkZ90Xq0 id 47093 group 7 { iXcbX90.TlZa9c91
 iXcbX90.TlZbXZ3
 iXcbX90.Tl94
 iXcbX90.TlYqYc6
 ib1.TlYqYc6
 iYqq2.TlZa9c91
 iYqq2.TlaXX9a2
 iYqq2.Tl94
 iYqq2.Tl95
 icbcacX3.Tla9X0
 icbcacX3.TlZa9c91
 icbcacX3.TlZbXZ3
 icbcacX3.Tl94
 iaqZ4.TlaXX9a2
 iaqZ4.TlYqYc6
 iZqZccX5.Tla9X0
 iZqZccX5.TlZa9c91
 ia6.Tla9X0
 ia6.TlaXX9a2
 ia6.TlZbXZ3
 }
    packet Pk0q1 id 20002 group 8 { iXcbX90.TlaXX9a2
 ib1.Tla9X0
 ib1.TlZa9c91
 ib1.TlaXX9a2
 ib1.TlZbXZ3
 iYqq2.Tla9X0
 iYqq2.TlZa9c91
 icbcacX3.Tl95
 iaqZ4.Tla9X0
 iaqZ4.Tla9X0
 iZqZccX5.TlZbXZ3
 iZqZccX5.Tl95
 ia6.Tl94
 ia6.Tl95
 }
  } omit { iXcbX90.Tla9X0
 iXcbX90.Tl95
 ib1.Tl94
 ib1.Tl95
 iYqq2.TlZbXZ3
 iYqq2.TlYqYc6
 icbcacX3.TlaXX9a2
 icbcacX3.TlYqYc6
 iaqZ4.TlZa9c91
 iaqZ4.TlZbXZ3
 iaqZ4.Tl94
 iaqZ4.Tl95
 iZqZccX5.TlaXX9a2
 iZqZccX5.Tl94
 iZqZccX5.TlYqYc6
 ia6.TlZa9c91
 ia6.TlYqYc6
 }
  telemetry packets PSq2 {
    packet PkYbZ90 id 48247 group 0 { ib1.Tl94
 ib1.Tl95
 ib1.TlYqYc6
 iYqq2.Tla9X0
 icbcacX3.TlaXX9a2
 icbcacX3.Tl94
 icbcacX3.TlYqYc6
 iaqZ4.TlZbXZ3
 iaqZ4.TlYqYc6
 iZqZccX5.Tla9X0
 iZqZccX5.TlaXX9a2
 ia6.TlZbXZ3
 ia6.Tl95
 }
    packet PkXqc0X1 id 29805 group 8 { iXcbX90.TlZbXZ3
 iXcbX90.Tl95
 ib1.Tla9X0
 ib1.TlZa9c91
 ib1.TlZbXZ3
 iYqq2.TlZa9c91
 iYqq2.TlaXX9a2
 iYqq2.Tl95
 icbcacX3.Tl95
 iaqZ4.TlaXX9a2
 iaqZ4.TlaXX9a2
 iaqZ4.Tl94
 iZqZccX5.TlZa9c91
 iZqZccX5.TlZbXZ3
 }
    packet Pk_0_2 id 21432 group 8 { iXcbX90.Tla9X0
 iXcbX90.TlaXX9a2
 iXcbX90.Tl94
 iXcbX90.TlYqYc6
 ib1.TlaXX9a2
 ib1.Tl95
 icbcacX3.Tla9X0
 icbcacX3.TlZa9c91
 iaqZ4.Tla9X0
 iaqZ4.TlZa9c91
 iZqZccX5.Tl95
 ia6.Tla9X0
 ia6.TlZa9c91
 ia6.Tl94
 }
  } omit { iXcbX90.TlZa9c91
 iYqq2.TlZbXZ3
 iYqq2.Tl94
 iYqq2.TlYqYc6
 icbcacX3.TlZbXZ3
 iaqZ4.Tl95
 iZqZccX5.Tl94
 iZqZccX5.TlYqYc6
 ia6.TlaXX9a2
 ia6.TlYqYc6
 }
  telemetry packets PSb0a_Z03 {
    packet PkYY0 id 61867 group 9 { ib1.TlZa9c91
 iYqq2.TlZbXZ3
 icbcacX3.TlZa9c91
 icbcacX3.TlaXX9a2
 icbcacX3.Tl95
 iaqZ4.Tla9X0
 iaqZ4.TlZbXZ3
 iZqZccX5.TlZa9c91
 iZqZccX5.TlZbXZ3
 iZqZccX5.Tl95
 ia6.Tla9X0
 ia6.Tl94
 ia6.Tl95
 }
    packet PkY1 id 57839 group 6 { iXcbX90.Tla9X0
 iXcbX90.Tl95
 ib1.Tl94
 ib1.TlYqYc6
 icbcacX3.Tla9X0
 icbcacX3.TlZbXZ3
 icbcacX3.TlYqYc6
 iaqZ4.TlaXX9a2
 iZqZccX5.Tl94
 }
    packet PkqZYbc92 id 48029 group 3 { iXcbX90.TlZa9c91
 ib1.Tla9X0
 iYqq2.TlaXX9a2
 iYqq2.Tl94
 iYqq2.Tl95
 iaqZ4.Tl94
 iZqZccX5.Tla9X0
 iZqZccX5.TlaXX9a2
 iZqZccX5.TlaXX9a2
 }
    packet Pk_93 id 56710 group 2 { iXcbX90.Tl94
 iXcbX90.TlYqYc6
 ib1.TlaXX9a2
 iYqq2.Tla9X0
 iaqZ4.TlYqYc6
 iZqZccX5.Tl94
 iZqZccX5.TlYqYc6
 ia6.TlZa9c91
 ia6.TlaXX9a2
 ia6.TlZbXZ3
 ia6.TlYqYc6
 }
  } omit { iXcbX90.TlaXX9a2
 iXcbX90.TlZbXZ3
 ib1.TlZbXZ3
 ib1.Tl95
 iYqq2.TlZa9c91
 iYqq2.TlYqYc6
 icbcacX3.Tl94
 iaqZ4.TlZa9c91
 iaqZ4.Tl95
 }
  telemetry packets PScqX9b94 {
    packet PkXaqa0 id 43756 group 8 { iXcbX90.TlZa9c91
 iXcbX90.TlZa9c91
 iXcbX90.TlaXX9a2
 iXcbX90.TlZbXZ3
 iXcbX90.Tl94
 iXcbX90.Tl95
 ib1.TlZbXZ3
 ib1.Tl95
 iYqq2.Tla9X0
 iYqq2.TlaXX9a2
 iYqq2.TlZbXZ3
 iYqq2.Tl94
 iYqq2.Tl95
 icbcacX3.TlZa9c91
 iaqZ4.Tla9X0
 iaqZ4.Tl94
 iZqZccX5.TlaXX9a2
 iZqZccX5.TlZbXZ3
 iZqZccX5.Tl94
 iZqZccX5.Tl95
 ia6.Tla9X0
 ia6.Tla9X0
 ia6.TlZa9c91
 ia6.TlaXX9a2
 }
  } omit { iXcbX90.Tla9X0
 iXcbX90.TlYqYc6
 ib1.Tla9X0
 ib1.TlZa9c91
 ib1.TlaXX9a2
 ib1.Tl94
 ib1.TlYqYc6
 iYqq2.TlZa9c91
 iYqq2.TlYqYc6
 icbcacX3.Tla9X0
 icbcacX3.TlaXX9a2
 icbcacX3.TlZbXZ3
 icbcacX3.Tl94
 icbcacX3.Tl95
 icbcacX3.TlYqYc6
 iaqZ4.TlZa9c91
 iaqZ4.TlaXX9a2
 iaqZ4.TlZbXZ3
 iaqZ4.Tl95
 iaqZ4.TlYqYc6
 iZqZccX5.Tla9X0
 iZqZccX5.TlZa9c91
 iZqZccX5.TlYqYc6
 ia6.TlZbXZ3
 ia6.Tl94
 ia6.Tl95
 ia6.TlYqYc6
 }
  telemetry packets PSa95 {
    packet Pk_0Y0 id 48964 group 6 { iXcbX90.TlZa9c91
 iXcbX90.TlaXX9a2
 ib1.Tla9X0
 iYqq2.TlaXX9a2
 iYqq2.Tl95
 icbcacX3.Tla9X0
 iaqZ4.TlaXX9a2
 }
    packet Pkcq_X_1 id 45505 group 4 { ib1.TlYqYc6
 icbcacX3.TlZbXZ3
 iaqZ4.TlYqYc6
 iZqZccX5.TlZa9c91
 ia6.TlZa9c91
 }
    packet PkcY02 id 18571 group 3 { ib1.TlZa9c91
 ib1.TlZbXZ3
 iYqq2.Tla9X0
 iYqq2.TlZa9c91
 icbcacX3.TlYqYc6
 iaqZ4.TlZbXZ3
 iZqZccX5.Tl94
 iZqZccX5.TlYqYc6
 }
    packet Pk0b3 id 28865 group 7 { iYqq2.Tl94
 iaqZ4.Tl95
 ia6.TlaXX9a2
 }
    packet PkcbYqa4 id 30549 group 2 { iYqq2.TlZbXZ3
 iYqq2.TlYqYc6
 icbcacX3.TlaXX9a2
 icbcacX3.Tl94
 iaqZ4.TlZa9c91
 iaqZ4.Tl94
 iZqZccX5.Tla9X0
 }
    packet Pk_ZZ5 id 48215 group 2 { iXcbX90.Tla9X0
 iXcbX90.Tl94
 iXcbX90.TlYqYc6
 ib1.Tl95
 iYqq2.TlZa9c91
 iaqZ4.Tla9X0
 ia6.Tla9X0
 ia6.Tl95
 }
    packet Pkq6 id 9960 group 8 { iXcbX90.TlZbXZ3
 ib1.TlaXX9a2
 icbcacX3.TlZa9c91
 iZqZccX5.TlaXX9a2
 ia6.TlZbXZ3
 ia6.Tl95
 }
  } omit { iXcbX90.Tl95
 ib1.Tl94
 icbcacX3.Tl95
 iZqZccX5.TlZbXZ3
 iZqZccX5.Tl95
 ia6.Tl94
 ia6.TlYqYc6
 }
  telemetry packets PS06 {
    packet Pk09090 id 34132 group 7 { iYqq2.Tl94
 icbcacX3.Tl94
 icbcacX3.TlYqYc6
 iaqZ4.TlZbXZ3
 iaqZ4.Tl95
 iZqZccX5.Tl94
 ia6.TlZa9c91
 }
    packet Pkqa91 id 7890 group 3 { iXcbX90.Tla9X0
 ib1.TlZbXZ3
 iYqq2.TlZa9c91
 icbcacX3.Tla9X0
 icbcacX3.TlZa9c91
 iaqZ4.TlZa9c91
 iaqZ4.TlZbXZ3
 iZqZccX5.Tla9X0
 }
    packet Pkqc_qYq2 id 57911 group 5 { iXcbX90.TlaXX9a2
 ib1.TlaXX9a2
 ib1.Tl94
 icbcacX3.Tl95
 iaqZ4.TlaXX9a2
 iaqZ4.TlYqYc6
 iZqZccX5.Tla9X0
 iZqZccX5.TlZa9c91
 iZqZccX5.Tl95
 ia6.TlZa9c91
 ia6.Tl94
 }
    packet PkaYc_3 id 8789 group 3 { iXcbX90.Tl94
 iXcbX90.TlYqYc6
 iYqq2.TlaXX9a2
 iYqq2.TlZbXZ3
 icbcacX3.TlZbXZ3
 iZqZccX5.TlaXX9a2
 }
    packet Pk_ZbX_4 id 63373 group 4 { iXcbX90.TlaXX9a2
 iXcbX90.TlZbXZ3
 iXcbX90.Tl95
 iYqq2.Tla9X0
 iYqq2.Tl95
 iYqq2.TlYqYc6
 icbcacX3.Tl94
 iaqZ4.TlaXX9a2
 iaqZ4.Tl94
 ia6.TlaXX9a2
 ia6.Tl95
 }
  } omit { iXcbX90.TlZa9c91
 ib1.Tla9X0
 ib1.TlZa9c91
 ib1.Tl95
 ib1.TlYqYc6
 icbcacX3.TlaXX9a2
 iaqZ4.Tla9X0
 iZqZccX5.TlZbXZ3
 iZqZccX5.TlYqYc6
 ia6.Tla9X0
 ia6.TlZbXZ3
 ia6.TlYqYc6
 }
}
