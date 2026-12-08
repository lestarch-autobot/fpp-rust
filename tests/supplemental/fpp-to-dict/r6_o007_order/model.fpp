module M {
enum E { Z0y, aK, QZ, aBaA00ABA, QaKxABy, ax0aBa_Kbz, __A }
struct S { YKybAxxyB: U8, Z_: U8, baxB9y_0kZ: U8, q9ZzBkbYkB: U8, bz_9ZY9zxA: U8, b0bkZb90a: U8, bxkKZZYZx: U8 }
type qk9AKAz9Yy = U8
dictionary type b = U16
array YyK9zY0yZa = [2] S
enum qbxA9a { A, B }
dictionary type XbYB0 = U16
dictionary type _Ab90_zb = U16
struct _zY0Zy0Bb { x: U8 }
dictionary constant by0aBAB9 = 1
dictionary constant cZ = E.Z0y
dictionary constant aa = "s"
dictionary constant cAZxaAKBx = E.Z0y
dictionary constant _yz = "s"
dictionary constant ZZ9AAK9999 = true
dictionary constant Yb = E.Z0y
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
  async command caB_ZbY_a
  async command QyKAY
  async command YZbZkB__k
  async command QyBxkk
  async command XK0Y
  async command X_9Z
  async command a
  event YzBYxZ9k severity activity high format "x"
  event ZABAB9 severity activity high format "x"
  event XB9xxK severity activity high format "x"
  event ayZkyAKy severity activity high format "x"
  event bkYkB9b severity activity high format "x"
  event _AkY09 severity activity high format "x"
  event _Y severity activity high format "x"
  telemetry cba: M.S
  telemetry c9kybxKx9y: M.S
  telemetry Z__: M.S
  telemetry c: M.S
  telemetry a_: M.S
  telemetry cKBKKBa: M.S
  telemetry Yz_B: M.S
  param Z_0Kb: U8
  param a9yxK_: U8
  param _b_b__aK9: U8
  param cakkbbb9xY: U8
  param baZy___9k: U8
  param baBBzakA_: U8
  param qakA9Zx_x: U8
  product record QYz9: M.E
  product record Qk9_BY_z_: M.E
  product record Xb0A09ZA: M.E
  product record XAByzkA: M.E
  product record cbzb9B: M.E
  product record b9byKBb: M.E
  product record _0Z0BZZAY: M.E
  product container Z
  product container Z99Ya0Z_x
  product container YAAkBAAzz
  product container azk
  product container cKyKz0b
  product container Qx9YZAzak
  product container cAzayAk

}
instance Yx: C base id 65536 queue size 10 stack size 1024 priority 1
instance Xz: C base id 131072 queue size 10 stack size 1024 priority 1
instance baZ_0zxb: C base id 196608 queue size 10 stack size 1024 priority 1
instance aYBAbzabB: C base id 262144 queue size 10 stack size 1024 priority 1
instance Y_kBz: C base id 327680 queue size 10 stack size 1024 priority 1
instance qybzZkaza: C base id 393216 queue size 10 stack size 1024 priority 1
instance QB_9B9AyK: C base id 458752 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance Yx
  instance Xz
  instance baZ_0zxb
  instance Y_kBz
  instance QB_9B9AyK
  instance aYBAbzabB
  instance qybzZkaza
  telemetry packets QYYk_b_ {
    packet XZBK group 0 { QB_9B9AyK.Yz_B }
    packet cZaKbaA group 2 {  }
    packet YbaAyK0 group 1 {  }
    packet QxBYz group 5 { QB_9B9AyK.cba, Y_kBz.cba, baZ_0zxb.Z__ }
    packet abbz9azZ group 4 { Yx.a_ }
    packet ZZBazBZba group 4 { aYBAbzabB.cKBKKBa }
    packet ZA9z_yB group 5 { qybzZkaza.Z__, aYBAbzabB.c, Xz.Z__ }
  } omit { Yx.cba, Yx.c9kybxKx9y, Yx.Z__, Yx.c, Yx.cKBKKBa, Yx.Yz_B, Xz.cba, Xz.c9kybxKx9y, Xz.c, Xz.a_, Xz.cKBKKBa, Xz.Yz_B, baZ_0zxb.cba, baZ_0zxb.c9kybxKx9y, baZ_0zxb.c, baZ_0zxb.a_, baZ_0zxb.cKBKKBa, baZ_0zxb.Yz_B, Y_kBz.c9kybxKx9y, Y_kBz.Z__, Y_kBz.c, Y_kBz.a_, Y_kBz.cKBKKBa, Y_kBz.Yz_B, QB_9B9AyK.c9kybxKx9y, QB_9B9AyK.Z__, QB_9B9AyK.c, QB_9B9AyK.a_, QB_9B9AyK.cKBKKBa, aYBAbzabB.cba, aYBAbzabB.c9kybxKx9y, aYBAbzabB.Z__, aYBAbzabB.a_, aYBAbzabB.Yz_B, qybzZkaza.cba, qybzZkaza.c9kybxKx9y, qybzZkaza.c, qybzZkaza.a_, qybzZkaza.cKBKKBa, qybzZkaza.Yz_B }
  telemetry packets QKKkaKyxkY {
    packet XZBK group 0 { QB_9B9AyK.Yz_B }
    packet cZaKbaA group 2 {  }
    packet YbaAyK0 group 1 {  }
    packet QxBYz group 5 { QB_9B9AyK.cba, Y_kBz.cba, baZ_0zxb.Z__ }
    packet abbz9azZ group 4 { Yx.a_ }
    packet ZZBazBZba group 4 { aYBAbzabB.cKBKKBa }
    packet ZA9z_yB group 5 { qybzZkaza.Z__, aYBAbzabB.c, Xz.Z__ }
  } omit { Yx.cba, Yx.c9kybxKx9y, Yx.Z__, Yx.c, Yx.cKBKKBa, Yx.Yz_B, Xz.cba, Xz.c9kybxKx9y, Xz.c, Xz.a_, Xz.cKBKKBa, Xz.Yz_B, baZ_0zxb.cba, baZ_0zxb.c9kybxKx9y, baZ_0zxb.c, baZ_0zxb.a_, baZ_0zxb.cKBKKBa, baZ_0zxb.Yz_B, Y_kBz.c9kybxKx9y, Y_kBz.Z__, Y_kBz.c, Y_kBz.a_, Y_kBz.cKBKKBa, Y_kBz.Yz_B, QB_9B9AyK.c9kybxKx9y, QB_9B9AyK.Z__, QB_9B9AyK.c, QB_9B9AyK.a_, QB_9B9AyK.cKBKKBa, aYBAbzabB.cba, aYBAbzabB.c9kybxKx9y, aYBAbzabB.Z__, aYBAbzabB.a_, aYBAbzabB.Yz_B, qybzZkaza.cba, qybzZkaza.c9kybxKx9y, qybzZkaza.c, qybzZkaza.a_, qybzZkaza.cKBKKBa, qybzZkaza.Yz_B }
  telemetry packets Xa {
    packet XZBK group 0 { QB_9B9AyK.Yz_B }
    packet cZaKbaA group 2 {  }
    packet YbaAyK0 group 1 {  }
    packet QxBYz group 5 { QB_9B9AyK.cba, Y_kBz.cba, baZ_0zxb.Z__ }
    packet abbz9azZ group 4 { Yx.a_ }
    packet ZZBazBZba group 4 { aYBAbzabB.cKBKKBa }
    packet ZA9z_yB group 5 { qybzZkaza.Z__, aYBAbzabB.c, Xz.Z__ }
  } omit { Yx.cba, Yx.c9kybxKx9y, Yx.Z__, Yx.c, Yx.cKBKKBa, Yx.Yz_B, Xz.cba, Xz.c9kybxKx9y, Xz.c, Xz.a_, Xz.cKBKKBa, Xz.Yz_B, baZ_0zxb.cba, baZ_0zxb.c9kybxKx9y, baZ_0zxb.c, baZ_0zxb.a_, baZ_0zxb.cKBKKBa, baZ_0zxb.Yz_B, Y_kBz.c9kybxKx9y, Y_kBz.Z__, Y_kBz.c, Y_kBz.a_, Y_kBz.cKBKKBa, Y_kBz.Yz_B, QB_9B9AyK.c9kybxKx9y, QB_9B9AyK.Z__, QB_9B9AyK.c, QB_9B9AyK.a_, QB_9B9AyK.cKBKKBa, aYBAbzabB.cba, aYBAbzabB.c9kybxKx9y, aYBAbzabB.Z__, aYBAbzabB.a_, aYBAbzabB.Yz_B, qybzZkaza.cba, qybzZkaza.c9kybxKx9y, qybzZkaza.c, qybzZkaza.a_, qybzZkaza.cKBKKBa, qybzZkaza.Yz_B }
  telemetry packets ayZ {
    packet XZBK group 0 { QB_9B9AyK.Yz_B }
    packet cZaKbaA group 2 {  }
    packet YbaAyK0 group 1 {  }
    packet QxBYz group 5 { QB_9B9AyK.cba, Y_kBz.cba, baZ_0zxb.Z__ }
    packet abbz9azZ group 4 { Yx.a_ }
    packet ZZBazBZba group 4 { aYBAbzabB.cKBKKBa }
    packet ZA9z_yB group 5 { qybzZkaza.Z__, aYBAbzabB.c, Xz.Z__ }
  } omit { Yx.cba, Yx.c9kybxKx9y, Yx.Z__, Yx.c, Yx.cKBKKBa, Yx.Yz_B, Xz.cba, Xz.c9kybxKx9y, Xz.c, Xz.a_, Xz.cKBKKBa, Xz.Yz_B, baZ_0zxb.cba, baZ_0zxb.c9kybxKx9y, baZ_0zxb.c, baZ_0zxb.a_, baZ_0zxb.cKBKKBa, baZ_0zxb.Yz_B, Y_kBz.c9kybxKx9y, Y_kBz.Z__, Y_kBz.c, Y_kBz.a_, Y_kBz.cKBKKBa, Y_kBz.Yz_B, QB_9B9AyK.c9kybxKx9y, QB_9B9AyK.Z__, QB_9B9AyK.c, QB_9B9AyK.a_, QB_9B9AyK.cKBKKBa, aYBAbzabB.cba, aYBAbzabB.c9kybxKx9y, aYBAbzabB.Z__, aYBAbzabB.a_, aYBAbzabB.Yz_B, qybzZkaza.cba, qybzZkaza.c9kybxKx9y, qybzZkaza.c, qybzZkaza.a_, qybzZkaza.cKBKKBa, qybzZkaza.Yz_B }
  telemetry packets bK9_aya {
    packet XZBK group 0 { QB_9B9AyK.Yz_B }
    packet cZaKbaA group 2 {  }
    packet YbaAyK0 group 1 {  }
    packet QxBYz group 5 { QB_9B9AyK.cba, Y_kBz.cba, baZ_0zxb.Z__ }
    packet abbz9azZ group 4 { Yx.a_ }
    packet ZZBazBZba group 4 { aYBAbzabB.cKBKKBa }
    packet ZA9z_yB group 5 { qybzZkaza.Z__, aYBAbzabB.c, Xz.Z__ }
  } omit { Yx.cba, Yx.c9kybxKx9y, Yx.Z__, Yx.c, Yx.cKBKKBa, Yx.Yz_B, Xz.cba, Xz.c9kybxKx9y, Xz.c, Xz.a_, Xz.cKBKKBa, Xz.Yz_B, baZ_0zxb.cba, baZ_0zxb.c9kybxKx9y, baZ_0zxb.c, baZ_0zxb.a_, baZ_0zxb.cKBKKBa, baZ_0zxb.Yz_B, Y_kBz.c9kybxKx9y, Y_kBz.Z__, Y_kBz.c, Y_kBz.a_, Y_kBz.cKBKKBa, Y_kBz.Yz_B, QB_9B9AyK.c9kybxKx9y, QB_9B9AyK.Z__, QB_9B9AyK.c, QB_9B9AyK.a_, QB_9B9AyK.cKBKKBa, aYBAbzabB.cba, aYBAbzabB.c9kybxKx9y, aYBAbzabB.Z__, aYBAbzabB.a_, aYBAbzabB.Yz_B, qybzZkaza.cba, qybzZkaza.c9kybxKx9y, qybzZkaza.c, qybzZkaza.a_, qybzZkaza.cKBKKBa, qybzZkaza.Yz_B }
}
