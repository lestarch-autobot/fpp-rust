module M {
enum E { qZzbbKyaZ_, qAZ_xYaY0b, qbbBaAb, QAkY0kYAzB, XAkzB0z, Z, X, _, _baB0YKA }
struct S { ak: U8, XZaA: U8, ca_Ax9_B0: U8, bBykAYx: U8, cxY: U8, a: U8, YyxKbYzYx: U8, _bx_: U8, aKy_xx: U8 }
struct bAKxZ9 { x: U8 }
dictionary type XBxYa0k = U16
type _B = E
type XzZKAzyz = E
dictionary array bkaa0k_k0 = [2] U8
struct qYkBxY { x: U8 }
dictionary type byBAk0_ = U16
dictionary type ZZbyzbYKz = U16
array cbAxb = [4] S
dictionary constant YbbkyKAbk = E.qZzbbKyaZ_
dictionary constant X99 = -0x10
dictionary constant Q0Ab_9xz_ = -0x10
dictionary constant b = true
dictionary constant _z___ykAy = 1.5
dictionary constant QAYBY = 1
dictionary constant cA = -0x10
dictionary constant qa9yYayx = -0x10
dictionary constant aB9BZK = 1
}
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
  async command a0xAABa
  async command ax9__9
  async command aZ
  async command ba99xb
  async command _KbAZyB9
  async command cBAA
  async command aA
  async command bAYa9y
  async command QZKy
  event bazk severity activity high format "x"
  event Qa9z severity activity high format "x"
  event a_ severity activity high format "x"
  event YKZxKBya severity activity high format "x"
  event Yza severity activity high format "x"
  event ck0azK severity activity high format "x"
  event ZB0xZ9xZ severity activity high format "x"
  event _BAzz99 severity activity high format "x"
  event q0bZ0aZA severity activity high format "x"
  telemetry c_aBBY: M.S
  telemetry ZyA: M.S
  telemetry ZxxkyY0B: M.S
  telemetry QAay_0: M.S
  telemetry qKYZ: M.S
  telemetry QA9Yaz_BA: M.S
  telemetry bZb: M.S
  telemetry bKk0yK00x: M.S
  telemetry Q_Y: M.S
  param ZzBZ0x: U8
  param ckKbxbazya: U8
  param Y_Kky0kA: U8
  param Yb_99: U8
  param XZb: U8
  param Za_zZaxb_k: U8
  param bbZBY_b0: U8
  param XBKyx0aK_: U8
  param a9ZaZk: U8
  product record _0yYB_Ab: M.E
  product record bzBk9_: M.E
  product record cay_ZyBba: M.E
  product record axByKZzYbZ: M.E
  product record YaA0KkB: M.E
  product record qYaZbKbx: M.E
  product record Xx0Kkk_bK: M.E
  product record _z0: M.E
  product record qKK: M.E
  product container b9_zzZxkK
  product container ZaBYay_9z
  product container bKaB
  product container qz
  product container YBaby
  product container _ZyZZ
  product container aYB
  product container YZZ_kYAA
  product container _baBxb_

}
instance _YyByZ: C base id 65536 queue size 10 stack size 1024 priority 1
instance Q0ab_Zz9z: C base id 131072 queue size 10 stack size 1024 priority 1
instance Yk_0YkA: C base id 196608 queue size 10 stack size 1024 priority 1
instance aKYyyB: C base id 262144 queue size 10 stack size 1024 priority 1
instance _Z9ZA: C base id 327680 queue size 10 stack size 1024 priority 1
instance _YbAyAkYy: C base id 393216 queue size 10 stack size 1024 priority 1
instance Z9az0A0: C base id 458752 queue size 10 stack size 1024 priority 1
instance Yx9b: C base id 524288 queue size 10 stack size 1024 priority 1
instance azYa: C base id 589824 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance Yk_0YkA
  instance _YbAyAkYy
  instance aKYyyB
  instance Yx9b
  instance _YyByZ
  instance Z9az0A0
  instance _Z9ZA
  instance Q0ab_Zz9z
  instance azYa
  telemetry packets bk {
    packet _zYbA__yz group 5 { azYa.QA9Yaz_BA, Z9az0A0.ZxxkyY0B, aKYyyB.QA9Yaz_BA }
    packet cbBz9zy group 5 { Z9az0A0.bKk0yK00x, _YbAyAkYy.QA9Yaz_BA }
    packet qyZy_kK9a group 4 { _YbAyAkYy.qKYZ, _YyByZ.c_aBBY }
    packet QKAA0kkK group 2 { Q0ab_Zz9z.ZyA, _YyByZ.bZb, Yx9b.bKk0yK00x }
    packet Zk group 4 { Q0ab_Zz9z.Q_Y, Yk_0YkA.QAay_0, aKYyyB.ZyA }
    packet qx_ group 0 {  }
    packet cY0_9Ax_ group 5 {  }
    packet a9YxA group 3 { Yk_0YkA.bKk0yK00x, _YyByZ.c_aBBY }
    packet YbzaKKZ_Y group 2 { aKYyyB.ZyA }
  } omit { Yk_0YkA.c_aBBY, Yk_0YkA.ZyA, Yk_0YkA.ZxxkyY0B, Yk_0YkA.qKYZ, Yk_0YkA.QA9Yaz_BA, Yk_0YkA.bZb, Yk_0YkA.Q_Y, _YbAyAkYy.c_aBBY, _YbAyAkYy.ZyA, _YbAyAkYy.ZxxkyY0B, _YbAyAkYy.QAay_0, _YbAyAkYy.bZb, _YbAyAkYy.bKk0yK00x, _YbAyAkYy.Q_Y, aKYyyB.c_aBBY, aKYyyB.ZxxkyY0B, aKYyyB.QAay_0, aKYyyB.qKYZ, aKYyyB.bZb, aKYyyB.bKk0yK00x, aKYyyB.Q_Y, Yx9b.c_aBBY, Yx9b.ZyA, Yx9b.ZxxkyY0B, Yx9b.QAay_0, Yx9b.qKYZ, Yx9b.QA9Yaz_BA, Yx9b.bZb, Yx9b.Q_Y, _YyByZ.ZyA, _YyByZ.ZxxkyY0B, _YyByZ.QAay_0, _YyByZ.qKYZ, _YyByZ.QA9Yaz_BA, _YyByZ.bKk0yK00x, _YyByZ.Q_Y, Z9az0A0.c_aBBY, Z9az0A0.ZyA, Z9az0A0.QAay_0, Z9az0A0.qKYZ, Z9az0A0.QA9Yaz_BA, Z9az0A0.bZb, Z9az0A0.Q_Y, _Z9ZA.c_aBBY, _Z9ZA.ZyA, _Z9ZA.ZxxkyY0B, _Z9ZA.QAay_0, _Z9ZA.qKYZ, _Z9ZA.QA9Yaz_BA, _Z9ZA.bZb, _Z9ZA.bKk0yK00x, _Z9ZA.Q_Y, Q0ab_Zz9z.c_aBBY, Q0ab_Zz9z.ZxxkyY0B, Q0ab_Zz9z.QAay_0, Q0ab_Zz9z.qKYZ, Q0ab_Zz9z.QA9Yaz_BA, Q0ab_Zz9z.bZb, Q0ab_Zz9z.bKk0yK00x, azYa.c_aBBY, azYa.ZyA, azYa.ZxxkyY0B, azYa.QAay_0, azYa.qKYZ, azYa.bZb, azYa.bKk0yK00x, azYa.Q_Y }
  telemetry packets cyZzB {
    packet _zYbA__yz group 5 { azYa.QA9Yaz_BA, Z9az0A0.ZxxkyY0B, aKYyyB.QA9Yaz_BA }
    packet cbBz9zy group 5 { Z9az0A0.bKk0yK00x, _YbAyAkYy.QA9Yaz_BA }
    packet qyZy_kK9a group 4 { _YbAyAkYy.qKYZ, _YyByZ.c_aBBY }
    packet QKAA0kkK group 2 { Q0ab_Zz9z.ZyA, _YyByZ.bZb, Yx9b.bKk0yK00x }
    packet Zk group 4 { Q0ab_Zz9z.Q_Y, Yk_0YkA.QAay_0, aKYyyB.ZyA }
    packet qx_ group 0 {  }
    packet cY0_9Ax_ group 5 {  }
    packet a9YxA group 3 { Yk_0YkA.bKk0yK00x, _YyByZ.c_aBBY }
    packet YbzaKKZ_Y group 2 { aKYyyB.ZyA }
  } omit { Yk_0YkA.c_aBBY, Yk_0YkA.ZyA, Yk_0YkA.ZxxkyY0B, Yk_0YkA.qKYZ, Yk_0YkA.QA9Yaz_BA, Yk_0YkA.bZb, Yk_0YkA.Q_Y, _YbAyAkYy.c_aBBY, _YbAyAkYy.ZyA, _YbAyAkYy.ZxxkyY0B, _YbAyAkYy.QAay_0, _YbAyAkYy.bZb, _YbAyAkYy.bKk0yK00x, _YbAyAkYy.Q_Y, aKYyyB.c_aBBY, aKYyyB.ZxxkyY0B, aKYyyB.QAay_0, aKYyyB.qKYZ, aKYyyB.bZb, aKYyyB.bKk0yK00x, aKYyyB.Q_Y, Yx9b.c_aBBY, Yx9b.ZyA, Yx9b.ZxxkyY0B, Yx9b.QAay_0, Yx9b.qKYZ, Yx9b.QA9Yaz_BA, Yx9b.bZb, Yx9b.Q_Y, _YyByZ.ZyA, _YyByZ.ZxxkyY0B, _YyByZ.QAay_0, _YyByZ.qKYZ, _YyByZ.QA9Yaz_BA, _YyByZ.bKk0yK00x, _YyByZ.Q_Y, Z9az0A0.c_aBBY, Z9az0A0.ZyA, Z9az0A0.QAay_0, Z9az0A0.qKYZ, Z9az0A0.QA9Yaz_BA, Z9az0A0.bZb, Z9az0A0.Q_Y, _Z9ZA.c_aBBY, _Z9ZA.ZyA, _Z9ZA.ZxxkyY0B, _Z9ZA.QAay_0, _Z9ZA.qKYZ, _Z9ZA.QA9Yaz_BA, _Z9ZA.bZb, _Z9ZA.bKk0yK00x, _Z9ZA.Q_Y, Q0ab_Zz9z.c_aBBY, Q0ab_Zz9z.ZxxkyY0B, Q0ab_Zz9z.QAay_0, Q0ab_Zz9z.qKYZ, Q0ab_Zz9z.QA9Yaz_BA, Q0ab_Zz9z.bZb, Q0ab_Zz9z.bKk0yK00x, azYa.c_aBBY, azYa.ZyA, azYa.ZxxkyY0B, azYa.QAay_0, azYa.qKYZ, azYa.bZb, azYa.bKk0yK00x, azYa.Q_Y }
  telemetry packets X9x_ {
    packet _zYbA__yz group 5 { azYa.QA9Yaz_BA, Z9az0A0.ZxxkyY0B, aKYyyB.QA9Yaz_BA }
    packet cbBz9zy group 5 { Z9az0A0.bKk0yK00x, _YbAyAkYy.QA9Yaz_BA }
    packet qyZy_kK9a group 4 { _YbAyAkYy.qKYZ, _YyByZ.c_aBBY }
    packet QKAA0kkK group 2 { Q0ab_Zz9z.ZyA, _YyByZ.bZb, Yx9b.bKk0yK00x }
    packet Zk group 4 { Q0ab_Zz9z.Q_Y, Yk_0YkA.QAay_0, aKYyyB.ZyA }
    packet qx_ group 0 {  }
    packet cY0_9Ax_ group 5 {  }
    packet a9YxA group 3 { Yk_0YkA.bKk0yK00x, _YyByZ.c_aBBY }
    packet YbzaKKZ_Y group 2 { aKYyyB.ZyA }
  } omit { Yk_0YkA.c_aBBY, Yk_0YkA.ZyA, Yk_0YkA.ZxxkyY0B, Yk_0YkA.qKYZ, Yk_0YkA.QA9Yaz_BA, Yk_0YkA.bZb, Yk_0YkA.Q_Y, _YbAyAkYy.c_aBBY, _YbAyAkYy.ZyA, _YbAyAkYy.ZxxkyY0B, _YbAyAkYy.QAay_0, _YbAyAkYy.bZb, _YbAyAkYy.bKk0yK00x, _YbAyAkYy.Q_Y, aKYyyB.c_aBBY, aKYyyB.ZxxkyY0B, aKYyyB.QAay_0, aKYyyB.qKYZ, aKYyyB.bZb, aKYyyB.bKk0yK00x, aKYyyB.Q_Y, Yx9b.c_aBBY, Yx9b.ZyA, Yx9b.ZxxkyY0B, Yx9b.QAay_0, Yx9b.qKYZ, Yx9b.QA9Yaz_BA, Yx9b.bZb, Yx9b.Q_Y, _YyByZ.ZyA, _YyByZ.ZxxkyY0B, _YyByZ.QAay_0, _YyByZ.qKYZ, _YyByZ.QA9Yaz_BA, _YyByZ.bKk0yK00x, _YyByZ.Q_Y, Z9az0A0.c_aBBY, Z9az0A0.ZyA, Z9az0A0.QAay_0, Z9az0A0.qKYZ, Z9az0A0.QA9Yaz_BA, Z9az0A0.bZb, Z9az0A0.Q_Y, _Z9ZA.c_aBBY, _Z9ZA.ZyA, _Z9ZA.ZxxkyY0B, _Z9ZA.QAay_0, _Z9ZA.qKYZ, _Z9ZA.QA9Yaz_BA, _Z9ZA.bZb, _Z9ZA.bKk0yK00x, _Z9ZA.Q_Y, Q0ab_Zz9z.c_aBBY, Q0ab_Zz9z.ZxxkyY0B, Q0ab_Zz9z.QAay_0, Q0ab_Zz9z.qKYZ, Q0ab_Zz9z.QA9Yaz_BA, Q0ab_Zz9z.bZb, Q0ab_Zz9z.bKk0yK00x, azYa.c_aBBY, azYa.ZyA, azYa.ZxxkyY0B, azYa.QAay_0, azYa.qKYZ, azYa.bZb, azYa.bKk0yK00x, azYa.Q_Y }
  telemetry packets XYyz9B0 {
    packet _zYbA__yz group 5 { azYa.QA9Yaz_BA, Z9az0A0.ZxxkyY0B, aKYyyB.QA9Yaz_BA }
    packet cbBz9zy group 5 { Z9az0A0.bKk0yK00x, _YbAyAkYy.QA9Yaz_BA }
    packet qyZy_kK9a group 4 { _YbAyAkYy.qKYZ, _YyByZ.c_aBBY }
    packet QKAA0kkK group 2 { Q0ab_Zz9z.ZyA, _YyByZ.bZb, Yx9b.bKk0yK00x }
    packet Zk group 4 { Q0ab_Zz9z.Q_Y, Yk_0YkA.QAay_0, aKYyyB.ZyA }
    packet qx_ group 0 {  }
    packet cY0_9Ax_ group 5 {  }
    packet a9YxA group 3 { Yk_0YkA.bKk0yK00x, _YyByZ.c_aBBY }
    packet YbzaKKZ_Y group 2 { aKYyyB.ZyA }
  } omit { Yk_0YkA.c_aBBY, Yk_0YkA.ZyA, Yk_0YkA.ZxxkyY0B, Yk_0YkA.qKYZ, Yk_0YkA.QA9Yaz_BA, Yk_0YkA.bZb, Yk_0YkA.Q_Y, _YbAyAkYy.c_aBBY, _YbAyAkYy.ZyA, _YbAyAkYy.ZxxkyY0B, _YbAyAkYy.QAay_0, _YbAyAkYy.bZb, _YbAyAkYy.bKk0yK00x, _YbAyAkYy.Q_Y, aKYyyB.c_aBBY, aKYyyB.ZxxkyY0B, aKYyyB.QAay_0, aKYyyB.qKYZ, aKYyyB.bZb, aKYyyB.bKk0yK00x, aKYyyB.Q_Y, Yx9b.c_aBBY, Yx9b.ZyA, Yx9b.ZxxkyY0B, Yx9b.QAay_0, Yx9b.qKYZ, Yx9b.QA9Yaz_BA, Yx9b.bZb, Yx9b.Q_Y, _YyByZ.ZyA, _YyByZ.ZxxkyY0B, _YyByZ.QAay_0, _YyByZ.qKYZ, _YyByZ.QA9Yaz_BA, _YyByZ.bKk0yK00x, _YyByZ.Q_Y, Z9az0A0.c_aBBY, Z9az0A0.ZyA, Z9az0A0.QAay_0, Z9az0A0.qKYZ, Z9az0A0.QA9Yaz_BA, Z9az0A0.bZb, Z9az0A0.Q_Y, _Z9ZA.c_aBBY, _Z9ZA.ZyA, _Z9ZA.ZxxkyY0B, _Z9ZA.QAay_0, _Z9ZA.qKYZ, _Z9ZA.QA9Yaz_BA, _Z9ZA.bZb, _Z9ZA.bKk0yK00x, _Z9ZA.Q_Y, Q0ab_Zz9z.c_aBBY, Q0ab_Zz9z.ZxxkyY0B, Q0ab_Zz9z.QAay_0, Q0ab_Zz9z.qKYZ, Q0ab_Zz9z.QA9Yaz_BA, Q0ab_Zz9z.bZb, Q0ab_Zz9z.bKk0yK00x, azYa.c_aBBY, azYa.ZyA, azYa.ZxxkyY0B, azYa.QAay_0, azYa.qKYZ, azYa.bZb, azYa.bKk0yK00x, azYa.Q_Y }
  telemetry packets bzbYY {
    packet _zYbA__yz group 5 { azYa.QA9Yaz_BA, Z9az0A0.ZxxkyY0B, aKYyyB.QA9Yaz_BA }
    packet cbBz9zy group 5 { Z9az0A0.bKk0yK00x, _YbAyAkYy.QA9Yaz_BA }
    packet qyZy_kK9a group 4 { _YbAyAkYy.qKYZ, _YyByZ.c_aBBY }
    packet QKAA0kkK group 2 { Q0ab_Zz9z.ZyA, _YyByZ.bZb, Yx9b.bKk0yK00x }
    packet Zk group 4 { Q0ab_Zz9z.Q_Y, Yk_0YkA.QAay_0, aKYyyB.ZyA }
    packet qx_ group 0 {  }
    packet cY0_9Ax_ group 5 {  }
    packet a9YxA group 3 { Yk_0YkA.bKk0yK00x, _YyByZ.c_aBBY }
    packet YbzaKKZ_Y group 2 { aKYyyB.ZyA }
  } omit { Yk_0YkA.c_aBBY, Yk_0YkA.ZyA, Yk_0YkA.ZxxkyY0B, Yk_0YkA.qKYZ, Yk_0YkA.QA9Yaz_BA, Yk_0YkA.bZb, Yk_0YkA.Q_Y, _YbAyAkYy.c_aBBY, _YbAyAkYy.ZyA, _YbAyAkYy.ZxxkyY0B, _YbAyAkYy.QAay_0, _YbAyAkYy.bZb, _YbAyAkYy.bKk0yK00x, _YbAyAkYy.Q_Y, aKYyyB.c_aBBY, aKYyyB.ZxxkyY0B, aKYyyB.QAay_0, aKYyyB.qKYZ, aKYyyB.bZb, aKYyyB.bKk0yK00x, aKYyyB.Q_Y, Yx9b.c_aBBY, Yx9b.ZyA, Yx9b.ZxxkyY0B, Yx9b.QAay_0, Yx9b.qKYZ, Yx9b.QA9Yaz_BA, Yx9b.bZb, Yx9b.Q_Y, _YyByZ.ZyA, _YyByZ.ZxxkyY0B, _YyByZ.QAay_0, _YyByZ.qKYZ, _YyByZ.QA9Yaz_BA, _YyByZ.bKk0yK00x, _YyByZ.Q_Y, Z9az0A0.c_aBBY, Z9az0A0.ZyA, Z9az0A0.QAay_0, Z9az0A0.qKYZ, Z9az0A0.QA9Yaz_BA, Z9az0A0.bZb, Z9az0A0.Q_Y, _Z9ZA.c_aBBY, _Z9ZA.ZyA, _Z9ZA.ZxxkyY0B, _Z9ZA.QAay_0, _Z9ZA.qKYZ, _Z9ZA.QA9Yaz_BA, _Z9ZA.bZb, _Z9ZA.bKk0yK00x, _Z9ZA.Q_Y, Q0ab_Zz9z.c_aBBY, Q0ab_Zz9z.ZxxkyY0B, Q0ab_Zz9z.QAay_0, Q0ab_Zz9z.qKYZ, Q0ab_Zz9z.QA9Yaz_BA, Q0ab_Zz9z.bZb, Q0ab_Zz9z.bKk0yK00x, azYa.c_aBBY, azYa.ZyA, azYa.ZxxkyY0B, azYa.QAay_0, azYa.qKYZ, azYa.bZb, azYa.bKk0yK00x, azYa.Q_Y }
}
