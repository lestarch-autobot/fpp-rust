module M {
enum E { X0bBYa, bBk, Q0ya, q909xBK0, bBkaYz_0, qYAyzAK, bxK0Aya, ZYA9 }
struct S { Qxkb: U8, ba9YBbKx9: U8, q_ZK0: U8, ckx: U8, bYZYZyK9_: U8, XbZ_z: U8, Qk: U8, QBZBazZBz: U8 }
dictionary array az0zKY0 = [2] U8
enum cAbyKaB { A, B }
array cAakk = [1] F32
type _Kbx0B = U8
array cx900Ax = [3] F32
type bYAaA = S
struct b_Zbk_9Yb { x: U8 }
dictionary array babZ = [2] U8
dictionary constant qY9 = -0x10
dictionary constant QY = true
dictionary constant q0KZ9BaBa9 = E.X0bBYa
dictionary constant bB = "s"
dictionary constant axayZK0_AY = E.X0bBYa
dictionary constant QB_BZ_0Y_y = "s"
dictionary constant X = -0x10
dictionary constant YzAYZ0ByzA = "s"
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
  async command ZyKAB
  async command q0xKzB
  async command Yx0Ky_Y
  async command ZxZy0B9K__
  async command bbA9Y
  async command YkAxKKz
  async command YkK_z
  async command YBZBBk_
  event qBKk severity activity high format "x"
  event QZ9k severity activity high format "x"
  event b0 severity activity high format "x"
  event bkx severity activity high format "x"
  event _ severity activity high format "x"
  event c severity activity high format "x"
  event XAA99 severity activity high format "x"
  event YAbxZKyAZk severity activity high format "x"
  telemetry aK: M.S
  telemetry cKAKBY: M.S
  telemetry akZBzYZZA_: M.S
  telemetry bZ0bbz0b0Y: M.S
  telemetry b_: M.S
  telemetry Xz: M.S
  telemetry cYBAaa: M.S
  telemetry QKb: M.S
  param QzBY_9: U8
  param bYAbYbBZB0: U8
  param cbk: U8
  param q: U8
  param qyxz0K0xyY: U8
  param ZY9KZYKk_b: U8
  param Yy9Kb: U8
  param Yy__k_zk: U8
  product record X_0kbK9y9A: M.E
  product record YaaKZ_z: M.E
  product record ZYaxbKY: M.E
  product record cxbkK0xy: M.E
  product record b_axYy: M.E
  product record ZAZyA9: M.E
  product record c9Zx: M.E
  product record Zkk0ZY: M.E
  product container aYy
  product container Z
  product container a_Z9
  product container Z_bzbyzk
  product container aYzxyz9K
  product container Y0K99
  product container by9ZbxYA
  product container Zy9Z9x0B__

}
instance c_K: C base id 65536 queue size 10 stack size 1024 priority 1
instance a_: C base id 131072 queue size 10 stack size 1024 priority 1
instance Yby0: C base id 196608 queue size 10 stack size 1024 priority 1
instance YAaa: C base id 262144 queue size 10 stack size 1024 priority 1
instance qZZa: C base id 327680 queue size 10 stack size 1024 priority 1
instance a: C base id 393216 queue size 10 stack size 1024 priority 1
instance czyzaaKBZZ: C base id 458752 queue size 10 stack size 1024 priority 1
instance bBKaKyA: C base id 524288 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance Yby0
  instance qZZa
  instance a_
  instance c_K
  instance czyzaaKBZZ
  instance a
  instance bBKaKyA
  instance YAaa
  telemetry packets XyAa {
    packet byY group 4 { c_K.cKAKBY, bBKaKyA.Xz }
    packet Z0yaz0YyBa group 4 { YAaa.QKb, a.akZBzYZZA_, a_.QKb, qZZa.bZ0bbz0b0Y }
    packet Yk group 5 { a_.bZ0bbz0b0Y, c_K.cYBAaa }
    packet qYbBa0 group 5 { c_K.Xz, a_.b_, qZZa.QKb, a.akZBzYZZA_ }
    packet Yz_zx group 2 { bBKaKyA.aK }
    packet akBYYYY group 3 { a.b_, qZZa.cKAKBY, bBKaKyA.QKb }
    packet XAkk group 5 { Yby0.QKb, a.bZ0bbz0b0Y, Yby0.aK, a.Xz }
    packet qYK group 0 { qZZa.akZBzYZZA_, qZZa.aK, YAaa.b_ }
  } omit { Yby0.cKAKBY, Yby0.akZBzYZZA_, Yby0.bZ0bbz0b0Y, Yby0.b_, Yby0.Xz, Yby0.cYBAaa, qZZa.b_, qZZa.Xz, qZZa.cYBAaa, a_.aK, a_.cKAKBY, a_.akZBzYZZA_, a_.Xz, a_.cYBAaa, c_K.aK, c_K.akZBzYZZA_, c_K.bZ0bbz0b0Y, c_K.b_, c_K.QKb, czyzaaKBZZ.aK, czyzaaKBZZ.cKAKBY, czyzaaKBZZ.akZBzYZZA_, czyzaaKBZZ.bZ0bbz0b0Y, czyzaaKBZZ.b_, czyzaaKBZZ.Xz, czyzaaKBZZ.cYBAaa, czyzaaKBZZ.QKb, a.aK, a.cKAKBY, a.cYBAaa, a.QKb, bBKaKyA.cKAKBY, bBKaKyA.akZBzYZZA_, bBKaKyA.bZ0bbz0b0Y, bBKaKyA.b_, bBKaKyA.cYBAaa, YAaa.aK, YAaa.cKAKBY, YAaa.akZBzYZZA_, YAaa.bZ0bbz0b0Y, YAaa.Xz, YAaa.cYBAaa }
  telemetry packets Z0YZ9x {
    packet byY group 4 { c_K.cKAKBY, bBKaKyA.Xz }
    packet Z0yaz0YyBa group 4 { YAaa.QKb, a.akZBzYZZA_, a_.QKb, qZZa.bZ0bbz0b0Y }
    packet Yk group 5 { a_.bZ0bbz0b0Y, c_K.cYBAaa }
    packet qYbBa0 group 5 { c_K.Xz, a_.b_, qZZa.QKb, a.akZBzYZZA_ }
    packet Yz_zx group 2 { bBKaKyA.aK }
    packet akBYYYY group 3 { a.b_, qZZa.cKAKBY, bBKaKyA.QKb }
    packet XAkk group 5 { Yby0.QKb, a.bZ0bbz0b0Y, Yby0.aK, a.Xz }
    packet qYK group 0 { qZZa.akZBzYZZA_, qZZa.aK, YAaa.b_ }
  } omit { Yby0.cKAKBY, Yby0.akZBzYZZA_, Yby0.bZ0bbz0b0Y, Yby0.b_, Yby0.Xz, Yby0.cYBAaa, qZZa.b_, qZZa.Xz, qZZa.cYBAaa, a_.aK, a_.cKAKBY, a_.akZBzYZZA_, a_.Xz, a_.cYBAaa, c_K.aK, c_K.akZBzYZZA_, c_K.bZ0bbz0b0Y, c_K.b_, c_K.QKb, czyzaaKBZZ.aK, czyzaaKBZZ.cKAKBY, czyzaaKBZZ.akZBzYZZA_, czyzaaKBZZ.bZ0bbz0b0Y, czyzaaKBZZ.b_, czyzaaKBZZ.Xz, czyzaaKBZZ.cYBAaa, czyzaaKBZZ.QKb, a.aK, a.cKAKBY, a.cYBAaa, a.QKb, bBKaKyA.cKAKBY, bBKaKyA.akZBzYZZA_, bBKaKyA.bZ0bbz0b0Y, bBKaKyA.b_, bBKaKyA.cYBAaa, YAaa.aK, YAaa.cKAKBY, YAaa.akZBzYZZA_, YAaa.bZ0bbz0b0Y, YAaa.Xz, YAaa.cYBAaa }
  telemetry packets cYkzya9K {
    packet byY group 4 { c_K.cKAKBY, bBKaKyA.Xz }
    packet Z0yaz0YyBa group 4 { YAaa.QKb, a.akZBzYZZA_, a_.QKb, qZZa.bZ0bbz0b0Y }
    packet Yk group 5 { a_.bZ0bbz0b0Y, c_K.cYBAaa }
    packet qYbBa0 group 5 { c_K.Xz, a_.b_, qZZa.QKb, a.akZBzYZZA_ }
    packet Yz_zx group 2 { bBKaKyA.aK }
    packet akBYYYY group 3 { a.b_, qZZa.cKAKBY, bBKaKyA.QKb }
    packet XAkk group 5 { Yby0.QKb, a.bZ0bbz0b0Y, Yby0.aK, a.Xz }
    packet qYK group 0 { qZZa.akZBzYZZA_, qZZa.aK, YAaa.b_ }
  } omit { Yby0.cKAKBY, Yby0.akZBzYZZA_, Yby0.bZ0bbz0b0Y, Yby0.b_, Yby0.Xz, Yby0.cYBAaa, qZZa.b_, qZZa.Xz, qZZa.cYBAaa, a_.aK, a_.cKAKBY, a_.akZBzYZZA_, a_.Xz, a_.cYBAaa, c_K.aK, c_K.akZBzYZZA_, c_K.bZ0bbz0b0Y, c_K.b_, c_K.QKb, czyzaaKBZZ.aK, czyzaaKBZZ.cKAKBY, czyzaaKBZZ.akZBzYZZA_, czyzaaKBZZ.bZ0bbz0b0Y, czyzaaKBZZ.b_, czyzaaKBZZ.Xz, czyzaaKBZZ.cYBAaa, czyzaaKBZZ.QKb, a.aK, a.cKAKBY, a.cYBAaa, a.QKb, bBKaKyA.cKAKBY, bBKaKyA.akZBzYZZA_, bBKaKyA.bZ0bbz0b0Y, bBKaKyA.b_, bBKaKyA.cYBAaa, YAaa.aK, YAaa.cKAKBY, YAaa.akZBzYZZA_, YAaa.bZ0bbz0b0Y, YAaa.Xz, YAaa.cYBAaa }
  telemetry packets qkBk_ykYa_ {
    packet byY group 4 { c_K.cKAKBY, bBKaKyA.Xz }
    packet Z0yaz0YyBa group 4 { YAaa.QKb, a.akZBzYZZA_, a_.QKb, qZZa.bZ0bbz0b0Y }
    packet Yk group 5 { a_.bZ0bbz0b0Y, c_K.cYBAaa }
    packet qYbBa0 group 5 { c_K.Xz, a_.b_, qZZa.QKb, a.akZBzYZZA_ }
    packet Yz_zx group 2 { bBKaKyA.aK }
    packet akBYYYY group 3 { a.b_, qZZa.cKAKBY, bBKaKyA.QKb }
    packet XAkk group 5 { Yby0.QKb, a.bZ0bbz0b0Y, Yby0.aK, a.Xz }
    packet qYK group 0 { qZZa.akZBzYZZA_, qZZa.aK, YAaa.b_ }
  } omit { Yby0.cKAKBY, Yby0.akZBzYZZA_, Yby0.bZ0bbz0b0Y, Yby0.b_, Yby0.Xz, Yby0.cYBAaa, qZZa.b_, qZZa.Xz, qZZa.cYBAaa, a_.aK, a_.cKAKBY, a_.akZBzYZZA_, a_.Xz, a_.cYBAaa, c_K.aK, c_K.akZBzYZZA_, c_K.bZ0bbz0b0Y, c_K.b_, c_K.QKb, czyzaaKBZZ.aK, czyzaaKBZZ.cKAKBY, czyzaaKBZZ.akZBzYZZA_, czyzaaKBZZ.bZ0bbz0b0Y, czyzaaKBZZ.b_, czyzaaKBZZ.Xz, czyzaaKBZZ.cYBAaa, czyzaaKBZZ.QKb, a.aK, a.cKAKBY, a.cYBAaa, a.QKb, bBKaKyA.cKAKBY, bBKaKyA.akZBzYZZA_, bBKaKyA.bZ0bbz0b0Y, bBKaKyA.b_, bBKaKyA.cYBAaa, YAaa.aK, YAaa.cKAKBY, YAaa.akZBzYZZA_, YAaa.bZ0bbz0b0Y, YAaa.Xz, YAaa.cYBAaa }
  telemetry packets Q9_9kyb {
    packet byY group 4 { c_K.cKAKBY, bBKaKyA.Xz }
    packet Z0yaz0YyBa group 4 { YAaa.QKb, a.akZBzYZZA_, a_.QKb, qZZa.bZ0bbz0b0Y }
    packet Yk group 5 { a_.bZ0bbz0b0Y, c_K.cYBAaa }
    packet qYbBa0 group 5 { c_K.Xz, a_.b_, qZZa.QKb, a.akZBzYZZA_ }
    packet Yz_zx group 2 { bBKaKyA.aK }
    packet akBYYYY group 3 { a.b_, qZZa.cKAKBY, bBKaKyA.QKb }
    packet XAkk group 5 { Yby0.QKb, a.bZ0bbz0b0Y, Yby0.aK, a.Xz }
    packet qYK group 0 { qZZa.akZBzYZZA_, qZZa.aK, YAaa.b_ }
  } omit { Yby0.cKAKBY, Yby0.akZBzYZZA_, Yby0.bZ0bbz0b0Y, Yby0.b_, Yby0.Xz, Yby0.cYBAaa, qZZa.b_, qZZa.Xz, qZZa.cYBAaa, a_.aK, a_.cKAKBY, a_.akZBzYZZA_, a_.Xz, a_.cYBAaa, c_K.aK, c_K.akZBzYZZA_, c_K.bZ0bbz0b0Y, c_K.b_, c_K.QKb, czyzaaKBZZ.aK, czyzaaKBZZ.cKAKBY, czyzaaKBZZ.akZBzYZZA_, czyzaaKBZZ.bZ0bbz0b0Y, czyzaaKBZZ.b_, czyzaaKBZZ.Xz, czyzaaKBZZ.cYBAaa, czyzaaKBZZ.QKb, a.aK, a.cKAKBY, a.cYBAaa, a.QKb, bBKaKyA.cKAKBY, bBKaKyA.akZBzYZZA_, bBKaKyA.bZ0bbz0b0Y, bBKaKyA.b_, bBKaKyA.cYBAaa, YAaa.aK, YAaa.cKAKBY, YAaa.akZBzYZZA_, YAaa.bZ0bbz0b0Y, YAaa.Xz, YAaa.cYBAaa }
}
