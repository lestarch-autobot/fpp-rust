module M {
enum E { qy_yZ, caZ9zyk, qB_ayxb9Zb, ZaxK, X_, ZkKAaaK, QA09, bb_Zx_b, ab_KA0x0y, qx0_ayYA, XZZKY, _AzBZ }
struct S { Z_xkk_: U8, c: U8, _a_aBy0: U8, aBkxAk_: U8, XAY: U8, Y: U8, _9Zxy: U8, a9ZBZz99Y: U8, qb9_: U8, ZBk: U8, XazkkZbBka: U8, Q: U8 }
dictionary array XAZ__baZky = [2] U8
enum YB { A, B }
array Q99yZzy9Y = [4] string
dictionary array czxKazZK = [2] U8
array QYkBYz_z = [4] string
array a = [4] S
array a_z = [3] E
type _BB = S
array _a_xxYzk = [4] S
struct a0xA0kB { x: U8 }
dictionary array QZyY0x = [2] U8
enum a0 { A, B }
dictionary constant baZZ = 1.5
dictionary constant YY0z = "s"
dictionary constant Xb_YZb_90 = 1
dictionary constant Q99k = "s"
dictionary constant a0_Y = -0x10
dictionary constant _y9yaA_xy = 1
dictionary constant YkYaZk = E.qy_yZ
dictionary constant qyzbb9 = E.qy_yZ
dictionary constant Xbz9a0kZz = E.qy_yZ
dictionary constant _z0KKkxZbb = "s"
dictionary constant _0xyzZ0 = E.qy_yZ
dictionary constant _00Kkbbk = "s"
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
  async command cKKBY
  async command azaakbBbB
  async command Ybkz
  async command by9_B9
  async command baybk0_9y
  async command YZyK0K0_
  async command aab9k
  async command ZK
  async command _0xZkAKbZ
  async command aA0A
  async command X
  async command bxYyYKaxBx
  event q9kZ severity activity high format "x"
  event _KZkB0Ayx severity activity high format "x"
  event Z severity activity high format "x"
  event ZzA severity activity high format "x"
  event qbyzaBBA90 severity activity high format "x"
  event ZkZZx0k severity activity high format "x"
  event qBxy_x severity activity high format "x"
  event ZB severity activity high format "x"
  event ZzxxbK_ severity activity high format "x"
  event qzZ0A severity activity high format "x"
  event by9bZ_bxxx severity activity high format "x"
  event YZzZZZ_ severity activity high format "x"
  telemetry qb: M.S
  telemetry _ZxZ: M.S
  telemetry ZzZ: M.S
  telemetry Za_Zy_A: M.S
  telemetry QK: M.S
  telemetry Yk9: M.S
  telemetry bbk9B: M.S
  telemetry YK: M.S
  telemetry XBzy: M.S
  telemetry bxb9: M.S
  telemetry Yb90990Z: M.S
  telemetry YBx_: M.S
  param qyyYxKYZZ: U8
  param _baAy: U8
  param Yyz9bYK: U8
  param QxZbz00: U8
  param aa9: U8
  param bzBbBAkK_: U8
  param _9zxABbKB: U8
  param _z_KZkBbB: U8
  param Xa__9: U8
  param bx_bKxKK: U8
  param aza90ZK: U8
  param _A: U8
  product record Q9_kKk_0_: M.E
  product record aZ0baZkA_: M.E
  product record YBz0z: M.E
  product record Q_Akyya: M.E
  product record YYzZAy: M.E
  product record b: M.E
  product record bAx: M.E
  product record ck_: M.E
  product record Qb_: M.E
  product record ZK0a: M.E
  product record c9x9Y: M.E
  product record ZKz: M.E
  product container a0kk0
  product container Xax
  product container ZzAx9Z
  product container _Zaxz_
  product container Q_azxK_ZbK
  product container aB_ykY
  product container XA
  product container bbY0KyZzka
  product container _ZZZ
  product container ayY9BK
  product container XAKAy99kb_
  product container X_k0YZBK

}
instance cyb_9Y9bAB: C base id 65536 queue size 10 stack size 1024 priority 1
instance _bzx: C base id 131072 queue size 10 stack size 1024 priority 1
instance b9y9_A: C base id 196608 queue size 10 stack size 1024 priority 1
instance _BbKxyb: C base id 262144 queue size 10 stack size 1024 priority 1
instance c_: C base id 327680 queue size 10 stack size 1024 priority 1
instance cyxyba: C base id 393216 queue size 10 stack size 1024 priority 1
instance XYK9YbbA: C base id 458752 queue size 10 stack size 1024 priority 1
instance qY__Bb9kbz: C base id 524288 queue size 10 stack size 1024 priority 1
instance QxB_KyzzA: C base id 589824 queue size 10 stack size 1024 priority 1
instance __z: C base id 655360 queue size 10 stack size 1024 priority 1
instance Qya0xa9K_b: C base id 720896 queue size 10 stack size 1024 priority 1
instance XkK_bya: C base id 786432 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance cyxyba
  instance XYK9YbbA
  instance __z
  instance QxB_KyzzA
  instance c_
  instance qY__Bb9kbz
  instance _BbKxyb
  instance b9y9_A
  instance _bzx
  instance XkK_bya
  instance cyb_9Y9bAB
  instance Qya0xa9K_b
  telemetry packets ZbbybY9Z {
    packet Q_ group 3 { __z._ZxZ }
    packet cAkb0 group 2 { XYK9YbbA.bxb9 }
    packet aabAAa group 2 { cyxyba.Yk9, b9y9_A.QK, qY__Bb9kbz._ZxZ }
    packet YzzYZA group 3 { qY__Bb9kbz.qb, XYK9YbbA.Yk9 }
    packet cxkYAY0K group 0 { c_.Za_Zy_A }
    packet _zZAAZ group 1 { __z.Za_Zy_A, Qya0xa9K_b.bxb9, cyxyba.YBx_ }
    packet YYZz group 5 { XYK9YbbA.qb, cyb_9Y9bAB.Yb90990Z }
    packet qZaAA0ab group 4 { cyxyba.Yk9 }
    packet X9y_KKk0 group 2 {  }
    packet c9bYYKK9z_ group 4 { __z.bbk9B }
    packet YaaK group 0 {  }
    packet X90_Zk group 4 {  }
  } omit { cyxyba.qb, cyxyba._ZxZ, cyxyba.ZzZ, cyxyba.Za_Zy_A, cyxyba.QK, cyxyba.bbk9B, cyxyba.YK, cyxyba.XBzy, cyxyba.bxb9, cyxyba.Yb90990Z, XYK9YbbA._ZxZ, XYK9YbbA.ZzZ, XYK9YbbA.Za_Zy_A, XYK9YbbA.QK, XYK9YbbA.bbk9B, XYK9YbbA.YK, XYK9YbbA.XBzy, XYK9YbbA.Yb90990Z, XYK9YbbA.YBx_, __z.qb, __z.ZzZ, __z.QK, __z.Yk9, __z.YK, __z.XBzy, __z.bxb9, __z.Yb90990Z, __z.YBx_, QxB_KyzzA.qb, QxB_KyzzA._ZxZ, QxB_KyzzA.ZzZ, QxB_KyzzA.Za_Zy_A, QxB_KyzzA.QK, QxB_KyzzA.Yk9, QxB_KyzzA.bbk9B, QxB_KyzzA.YK, QxB_KyzzA.XBzy, QxB_KyzzA.bxb9, QxB_KyzzA.Yb90990Z, QxB_KyzzA.YBx_, c_.qb, c_._ZxZ, c_.ZzZ, c_.QK, c_.Yk9, c_.bbk9B, c_.YK, c_.XBzy, c_.bxb9, c_.Yb90990Z, c_.YBx_, qY__Bb9kbz.ZzZ, qY__Bb9kbz.Za_Zy_A, qY__Bb9kbz.QK, qY__Bb9kbz.Yk9, qY__Bb9kbz.bbk9B, qY__Bb9kbz.YK, qY__Bb9kbz.XBzy, qY__Bb9kbz.bxb9, qY__Bb9kbz.Yb90990Z, qY__Bb9kbz.YBx_, _BbKxyb.qb, _BbKxyb._ZxZ, _BbKxyb.ZzZ, _BbKxyb.Za_Zy_A, _BbKxyb.QK, _BbKxyb.Yk9, _BbKxyb.bbk9B, _BbKxyb.YK, _BbKxyb.XBzy, _BbKxyb.bxb9, _BbKxyb.Yb90990Z, _BbKxyb.YBx_, b9y9_A.qb, b9y9_A._ZxZ, b9y9_A.ZzZ, b9y9_A.Za_Zy_A, b9y9_A.Yk9, b9y9_A.bbk9B, b9y9_A.YK, b9y9_A.XBzy, b9y9_A.bxb9, b9y9_A.Yb90990Z, b9y9_A.YBx_, _bzx.qb, _bzx._ZxZ, _bzx.ZzZ, _bzx.Za_Zy_A, _bzx.QK, _bzx.Yk9, _bzx.bbk9B, _bzx.YK, _bzx.XBzy, _bzx.bxb9, _bzx.Yb90990Z, _bzx.YBx_, XkK_bya.qb, XkK_bya._ZxZ, XkK_bya.ZzZ, XkK_bya.Za_Zy_A, XkK_bya.QK, XkK_bya.Yk9, XkK_bya.bbk9B, XkK_bya.YK, XkK_bya.XBzy, XkK_bya.bxb9, XkK_bya.Yb90990Z, XkK_bya.YBx_, cyb_9Y9bAB.qb, cyb_9Y9bAB._ZxZ, cyb_9Y9bAB.ZzZ, cyb_9Y9bAB.Za_Zy_A, cyb_9Y9bAB.QK, cyb_9Y9bAB.Yk9, cyb_9Y9bAB.bbk9B, cyb_9Y9bAB.YK, cyb_9Y9bAB.XBzy, cyb_9Y9bAB.bxb9, cyb_9Y9bAB.YBx_, Qya0xa9K_b.qb, Qya0xa9K_b._ZxZ, Qya0xa9K_b.ZzZ, Qya0xa9K_b.Za_Zy_A, Qya0xa9K_b.QK, Qya0xa9K_b.Yk9, Qya0xa9K_b.bbk9B, Qya0xa9K_b.YK, Qya0xa9K_b.XBzy, Qya0xa9K_b.Yb90990Z, Qya0xa9K_b.YBx_ }
  telemetry packets _b {
    packet Q_ group 3 { __z._ZxZ }
    packet cAkb0 group 2 { XYK9YbbA.bxb9 }
    packet aabAAa group 2 { cyxyba.Yk9, b9y9_A.QK, qY__Bb9kbz._ZxZ }
    packet YzzYZA group 3 { qY__Bb9kbz.qb, XYK9YbbA.Yk9 }
    packet cxkYAY0K group 0 { c_.Za_Zy_A }
    packet _zZAAZ group 1 { __z.Za_Zy_A, Qya0xa9K_b.bxb9, cyxyba.YBx_ }
    packet YYZz group 5 { XYK9YbbA.qb, cyb_9Y9bAB.Yb90990Z }
    packet qZaAA0ab group 4 { cyxyba.Yk9 }
    packet X9y_KKk0 group 2 {  }
    packet c9bYYKK9z_ group 4 { __z.bbk9B }
    packet YaaK group 0 {  }
    packet X90_Zk group 4 {  }
  } omit { cyxyba.qb, cyxyba._ZxZ, cyxyba.ZzZ, cyxyba.Za_Zy_A, cyxyba.QK, cyxyba.bbk9B, cyxyba.YK, cyxyba.XBzy, cyxyba.bxb9, cyxyba.Yb90990Z, XYK9YbbA._ZxZ, XYK9YbbA.ZzZ, XYK9YbbA.Za_Zy_A, XYK9YbbA.QK, XYK9YbbA.bbk9B, XYK9YbbA.YK, XYK9YbbA.XBzy, XYK9YbbA.Yb90990Z, XYK9YbbA.YBx_, __z.qb, __z.ZzZ, __z.QK, __z.Yk9, __z.YK, __z.XBzy, __z.bxb9, __z.Yb90990Z, __z.YBx_, QxB_KyzzA.qb, QxB_KyzzA._ZxZ, QxB_KyzzA.ZzZ, QxB_KyzzA.Za_Zy_A, QxB_KyzzA.QK, QxB_KyzzA.Yk9, QxB_KyzzA.bbk9B, QxB_KyzzA.YK, QxB_KyzzA.XBzy, QxB_KyzzA.bxb9, QxB_KyzzA.Yb90990Z, QxB_KyzzA.YBx_, c_.qb, c_._ZxZ, c_.ZzZ, c_.QK, c_.Yk9, c_.bbk9B, c_.YK, c_.XBzy, c_.bxb9, c_.Yb90990Z, c_.YBx_, qY__Bb9kbz.ZzZ, qY__Bb9kbz.Za_Zy_A, qY__Bb9kbz.QK, qY__Bb9kbz.Yk9, qY__Bb9kbz.bbk9B, qY__Bb9kbz.YK, qY__Bb9kbz.XBzy, qY__Bb9kbz.bxb9, qY__Bb9kbz.Yb90990Z, qY__Bb9kbz.YBx_, _BbKxyb.qb, _BbKxyb._ZxZ, _BbKxyb.ZzZ, _BbKxyb.Za_Zy_A, _BbKxyb.QK, _BbKxyb.Yk9, _BbKxyb.bbk9B, _BbKxyb.YK, _BbKxyb.XBzy, _BbKxyb.bxb9, _BbKxyb.Yb90990Z, _BbKxyb.YBx_, b9y9_A.qb, b9y9_A._ZxZ, b9y9_A.ZzZ, b9y9_A.Za_Zy_A, b9y9_A.Yk9, b9y9_A.bbk9B, b9y9_A.YK, b9y9_A.XBzy, b9y9_A.bxb9, b9y9_A.Yb90990Z, b9y9_A.YBx_, _bzx.qb, _bzx._ZxZ, _bzx.ZzZ, _bzx.Za_Zy_A, _bzx.QK, _bzx.Yk9, _bzx.bbk9B, _bzx.YK, _bzx.XBzy, _bzx.bxb9, _bzx.Yb90990Z, _bzx.YBx_, XkK_bya.qb, XkK_bya._ZxZ, XkK_bya.ZzZ, XkK_bya.Za_Zy_A, XkK_bya.QK, XkK_bya.Yk9, XkK_bya.bbk9B, XkK_bya.YK, XkK_bya.XBzy, XkK_bya.bxb9, XkK_bya.Yb90990Z, XkK_bya.YBx_, cyb_9Y9bAB.qb, cyb_9Y9bAB._ZxZ, cyb_9Y9bAB.ZzZ, cyb_9Y9bAB.Za_Zy_A, cyb_9Y9bAB.QK, cyb_9Y9bAB.Yk9, cyb_9Y9bAB.bbk9B, cyb_9Y9bAB.YK, cyb_9Y9bAB.XBzy, cyb_9Y9bAB.bxb9, cyb_9Y9bAB.YBx_, Qya0xa9K_b.qb, Qya0xa9K_b._ZxZ, Qya0xa9K_b.ZzZ, Qya0xa9K_b.Za_Zy_A, Qya0xa9K_b.QK, Qya0xa9K_b.Yk9, Qya0xa9K_b.bbk9B, Qya0xa9K_b.YK, Qya0xa9K_b.XBzy, Qya0xa9K_b.Yb90990Z, Qya0xa9K_b.YBx_ }
  telemetry packets c9kAa {
    packet Q_ group 3 { __z._ZxZ }
    packet cAkb0 group 2 { XYK9YbbA.bxb9 }
    packet aabAAa group 2 { cyxyba.Yk9, b9y9_A.QK, qY__Bb9kbz._ZxZ }
    packet YzzYZA group 3 { qY__Bb9kbz.qb, XYK9YbbA.Yk9 }
    packet cxkYAY0K group 0 { c_.Za_Zy_A }
    packet _zZAAZ group 1 { __z.Za_Zy_A, Qya0xa9K_b.bxb9, cyxyba.YBx_ }
    packet YYZz group 5 { XYK9YbbA.qb, cyb_9Y9bAB.Yb90990Z }
    packet qZaAA0ab group 4 { cyxyba.Yk9 }
    packet X9y_KKk0 group 2 {  }
    packet c9bYYKK9z_ group 4 { __z.bbk9B }
    packet YaaK group 0 {  }
    packet X90_Zk group 4 {  }
  } omit { cyxyba.qb, cyxyba._ZxZ, cyxyba.ZzZ, cyxyba.Za_Zy_A, cyxyba.QK, cyxyba.bbk9B, cyxyba.YK, cyxyba.XBzy, cyxyba.bxb9, cyxyba.Yb90990Z, XYK9YbbA._ZxZ, XYK9YbbA.ZzZ, XYK9YbbA.Za_Zy_A, XYK9YbbA.QK, XYK9YbbA.bbk9B, XYK9YbbA.YK, XYK9YbbA.XBzy, XYK9YbbA.Yb90990Z, XYK9YbbA.YBx_, __z.qb, __z.ZzZ, __z.QK, __z.Yk9, __z.YK, __z.XBzy, __z.bxb9, __z.Yb90990Z, __z.YBx_, QxB_KyzzA.qb, QxB_KyzzA._ZxZ, QxB_KyzzA.ZzZ, QxB_KyzzA.Za_Zy_A, QxB_KyzzA.QK, QxB_KyzzA.Yk9, QxB_KyzzA.bbk9B, QxB_KyzzA.YK, QxB_KyzzA.XBzy, QxB_KyzzA.bxb9, QxB_KyzzA.Yb90990Z, QxB_KyzzA.YBx_, c_.qb, c_._ZxZ, c_.ZzZ, c_.QK, c_.Yk9, c_.bbk9B, c_.YK, c_.XBzy, c_.bxb9, c_.Yb90990Z, c_.YBx_, qY__Bb9kbz.ZzZ, qY__Bb9kbz.Za_Zy_A, qY__Bb9kbz.QK, qY__Bb9kbz.Yk9, qY__Bb9kbz.bbk9B, qY__Bb9kbz.YK, qY__Bb9kbz.XBzy, qY__Bb9kbz.bxb9, qY__Bb9kbz.Yb90990Z, qY__Bb9kbz.YBx_, _BbKxyb.qb, _BbKxyb._ZxZ, _BbKxyb.ZzZ, _BbKxyb.Za_Zy_A, _BbKxyb.QK, _BbKxyb.Yk9, _BbKxyb.bbk9B, _BbKxyb.YK, _BbKxyb.XBzy, _BbKxyb.bxb9, _BbKxyb.Yb90990Z, _BbKxyb.YBx_, b9y9_A.qb, b9y9_A._ZxZ, b9y9_A.ZzZ, b9y9_A.Za_Zy_A, b9y9_A.Yk9, b9y9_A.bbk9B, b9y9_A.YK, b9y9_A.XBzy, b9y9_A.bxb9, b9y9_A.Yb90990Z, b9y9_A.YBx_, _bzx.qb, _bzx._ZxZ, _bzx.ZzZ, _bzx.Za_Zy_A, _bzx.QK, _bzx.Yk9, _bzx.bbk9B, _bzx.YK, _bzx.XBzy, _bzx.bxb9, _bzx.Yb90990Z, _bzx.YBx_, XkK_bya.qb, XkK_bya._ZxZ, XkK_bya.ZzZ, XkK_bya.Za_Zy_A, XkK_bya.QK, XkK_bya.Yk9, XkK_bya.bbk9B, XkK_bya.YK, XkK_bya.XBzy, XkK_bya.bxb9, XkK_bya.Yb90990Z, XkK_bya.YBx_, cyb_9Y9bAB.qb, cyb_9Y9bAB._ZxZ, cyb_9Y9bAB.ZzZ, cyb_9Y9bAB.Za_Zy_A, cyb_9Y9bAB.QK, cyb_9Y9bAB.Yk9, cyb_9Y9bAB.bbk9B, cyb_9Y9bAB.YK, cyb_9Y9bAB.XBzy, cyb_9Y9bAB.bxb9, cyb_9Y9bAB.YBx_, Qya0xa9K_b.qb, Qya0xa9K_b._ZxZ, Qya0xa9K_b.ZzZ, Qya0xa9K_b.Za_Zy_A, Qya0xa9K_b.QK, Qya0xa9K_b.Yk9, Qya0xa9K_b.bbk9B, Qya0xa9K_b.YK, Qya0xa9K_b.XBzy, Qya0xa9K_b.Yb90990Z, Qya0xa9K_b.YBx_ }
  telemetry packets aaa_YBkZ {
    packet Q_ group 3 { __z._ZxZ }
    packet cAkb0 group 2 { XYK9YbbA.bxb9 }
    packet aabAAa group 2 { cyxyba.Yk9, b9y9_A.QK, qY__Bb9kbz._ZxZ }
    packet YzzYZA group 3 { qY__Bb9kbz.qb, XYK9YbbA.Yk9 }
    packet cxkYAY0K group 0 { c_.Za_Zy_A }
    packet _zZAAZ group 1 { __z.Za_Zy_A, Qya0xa9K_b.bxb9, cyxyba.YBx_ }
    packet YYZz group 5 { XYK9YbbA.qb, cyb_9Y9bAB.Yb90990Z }
    packet qZaAA0ab group 4 { cyxyba.Yk9 }
    packet X9y_KKk0 group 2 {  }
    packet c9bYYKK9z_ group 4 { __z.bbk9B }
    packet YaaK group 0 {  }
    packet X90_Zk group 4 {  }
  } omit { cyxyba.qb, cyxyba._ZxZ, cyxyba.ZzZ, cyxyba.Za_Zy_A, cyxyba.QK, cyxyba.bbk9B, cyxyba.YK, cyxyba.XBzy, cyxyba.bxb9, cyxyba.Yb90990Z, XYK9YbbA._ZxZ, XYK9YbbA.ZzZ, XYK9YbbA.Za_Zy_A, XYK9YbbA.QK, XYK9YbbA.bbk9B, XYK9YbbA.YK, XYK9YbbA.XBzy, XYK9YbbA.Yb90990Z, XYK9YbbA.YBx_, __z.qb, __z.ZzZ, __z.QK, __z.Yk9, __z.YK, __z.XBzy, __z.bxb9, __z.Yb90990Z, __z.YBx_, QxB_KyzzA.qb, QxB_KyzzA._ZxZ, QxB_KyzzA.ZzZ, QxB_KyzzA.Za_Zy_A, QxB_KyzzA.QK, QxB_KyzzA.Yk9, QxB_KyzzA.bbk9B, QxB_KyzzA.YK, QxB_KyzzA.XBzy, QxB_KyzzA.bxb9, QxB_KyzzA.Yb90990Z, QxB_KyzzA.YBx_, c_.qb, c_._ZxZ, c_.ZzZ, c_.QK, c_.Yk9, c_.bbk9B, c_.YK, c_.XBzy, c_.bxb9, c_.Yb90990Z, c_.YBx_, qY__Bb9kbz.ZzZ, qY__Bb9kbz.Za_Zy_A, qY__Bb9kbz.QK, qY__Bb9kbz.Yk9, qY__Bb9kbz.bbk9B, qY__Bb9kbz.YK, qY__Bb9kbz.XBzy, qY__Bb9kbz.bxb9, qY__Bb9kbz.Yb90990Z, qY__Bb9kbz.YBx_, _BbKxyb.qb, _BbKxyb._ZxZ, _BbKxyb.ZzZ, _BbKxyb.Za_Zy_A, _BbKxyb.QK, _BbKxyb.Yk9, _BbKxyb.bbk9B, _BbKxyb.YK, _BbKxyb.XBzy, _BbKxyb.bxb9, _BbKxyb.Yb90990Z, _BbKxyb.YBx_, b9y9_A.qb, b9y9_A._ZxZ, b9y9_A.ZzZ, b9y9_A.Za_Zy_A, b9y9_A.Yk9, b9y9_A.bbk9B, b9y9_A.YK, b9y9_A.XBzy, b9y9_A.bxb9, b9y9_A.Yb90990Z, b9y9_A.YBx_, _bzx.qb, _bzx._ZxZ, _bzx.ZzZ, _bzx.Za_Zy_A, _bzx.QK, _bzx.Yk9, _bzx.bbk9B, _bzx.YK, _bzx.XBzy, _bzx.bxb9, _bzx.Yb90990Z, _bzx.YBx_, XkK_bya.qb, XkK_bya._ZxZ, XkK_bya.ZzZ, XkK_bya.Za_Zy_A, XkK_bya.QK, XkK_bya.Yk9, XkK_bya.bbk9B, XkK_bya.YK, XkK_bya.XBzy, XkK_bya.bxb9, XkK_bya.Yb90990Z, XkK_bya.YBx_, cyb_9Y9bAB.qb, cyb_9Y9bAB._ZxZ, cyb_9Y9bAB.ZzZ, cyb_9Y9bAB.Za_Zy_A, cyb_9Y9bAB.QK, cyb_9Y9bAB.Yk9, cyb_9Y9bAB.bbk9B, cyb_9Y9bAB.YK, cyb_9Y9bAB.XBzy, cyb_9Y9bAB.bxb9, cyb_9Y9bAB.YBx_, Qya0xa9K_b.qb, Qya0xa9K_b._ZxZ, Qya0xa9K_b.ZzZ, Qya0xa9K_b.Za_Zy_A, Qya0xa9K_b.QK, Qya0xa9K_b.Yk9, Qya0xa9K_b.bbk9B, Qya0xa9K_b.YK, Qya0xa9K_b.XBzy, Qya0xa9K_b.Yb90990Z, Qya0xa9K_b.YBx_ }
  telemetry packets ab_0y {
    packet Q_ group 3 { __z._ZxZ }
    packet cAkb0 group 2 { XYK9YbbA.bxb9 }
    packet aabAAa group 2 { cyxyba.Yk9, b9y9_A.QK, qY__Bb9kbz._ZxZ }
    packet YzzYZA group 3 { qY__Bb9kbz.qb, XYK9YbbA.Yk9 }
    packet cxkYAY0K group 0 { c_.Za_Zy_A }
    packet _zZAAZ group 1 { __z.Za_Zy_A, Qya0xa9K_b.bxb9, cyxyba.YBx_ }
    packet YYZz group 5 { XYK9YbbA.qb, cyb_9Y9bAB.Yb90990Z }
    packet qZaAA0ab group 4 { cyxyba.Yk9 }
    packet X9y_KKk0 group 2 {  }
    packet c9bYYKK9z_ group 4 { __z.bbk9B }
    packet YaaK group 0 {  }
    packet X90_Zk group 4 {  }
  } omit { cyxyba.qb, cyxyba._ZxZ, cyxyba.ZzZ, cyxyba.Za_Zy_A, cyxyba.QK, cyxyba.bbk9B, cyxyba.YK, cyxyba.XBzy, cyxyba.bxb9, cyxyba.Yb90990Z, XYK9YbbA._ZxZ, XYK9YbbA.ZzZ, XYK9YbbA.Za_Zy_A, XYK9YbbA.QK, XYK9YbbA.bbk9B, XYK9YbbA.YK, XYK9YbbA.XBzy, XYK9YbbA.Yb90990Z, XYK9YbbA.YBx_, __z.qb, __z.ZzZ, __z.QK, __z.Yk9, __z.YK, __z.XBzy, __z.bxb9, __z.Yb90990Z, __z.YBx_, QxB_KyzzA.qb, QxB_KyzzA._ZxZ, QxB_KyzzA.ZzZ, QxB_KyzzA.Za_Zy_A, QxB_KyzzA.QK, QxB_KyzzA.Yk9, QxB_KyzzA.bbk9B, QxB_KyzzA.YK, QxB_KyzzA.XBzy, QxB_KyzzA.bxb9, QxB_KyzzA.Yb90990Z, QxB_KyzzA.YBx_, c_.qb, c_._ZxZ, c_.ZzZ, c_.QK, c_.Yk9, c_.bbk9B, c_.YK, c_.XBzy, c_.bxb9, c_.Yb90990Z, c_.YBx_, qY__Bb9kbz.ZzZ, qY__Bb9kbz.Za_Zy_A, qY__Bb9kbz.QK, qY__Bb9kbz.Yk9, qY__Bb9kbz.bbk9B, qY__Bb9kbz.YK, qY__Bb9kbz.XBzy, qY__Bb9kbz.bxb9, qY__Bb9kbz.Yb90990Z, qY__Bb9kbz.YBx_, _BbKxyb.qb, _BbKxyb._ZxZ, _BbKxyb.ZzZ, _BbKxyb.Za_Zy_A, _BbKxyb.QK, _BbKxyb.Yk9, _BbKxyb.bbk9B, _BbKxyb.YK, _BbKxyb.XBzy, _BbKxyb.bxb9, _BbKxyb.Yb90990Z, _BbKxyb.YBx_, b9y9_A.qb, b9y9_A._ZxZ, b9y9_A.ZzZ, b9y9_A.Za_Zy_A, b9y9_A.Yk9, b9y9_A.bbk9B, b9y9_A.YK, b9y9_A.XBzy, b9y9_A.bxb9, b9y9_A.Yb90990Z, b9y9_A.YBx_, _bzx.qb, _bzx._ZxZ, _bzx.ZzZ, _bzx.Za_Zy_A, _bzx.QK, _bzx.Yk9, _bzx.bbk9B, _bzx.YK, _bzx.XBzy, _bzx.bxb9, _bzx.Yb90990Z, _bzx.YBx_, XkK_bya.qb, XkK_bya._ZxZ, XkK_bya.ZzZ, XkK_bya.Za_Zy_A, XkK_bya.QK, XkK_bya.Yk9, XkK_bya.bbk9B, XkK_bya.YK, XkK_bya.XBzy, XkK_bya.bxb9, XkK_bya.Yb90990Z, XkK_bya.YBx_, cyb_9Y9bAB.qb, cyb_9Y9bAB._ZxZ, cyb_9Y9bAB.ZzZ, cyb_9Y9bAB.Za_Zy_A, cyb_9Y9bAB.QK, cyb_9Y9bAB.Yk9, cyb_9Y9bAB.bbk9B, cyb_9Y9bAB.YK, cyb_9Y9bAB.XBzy, cyb_9Y9bAB.bxb9, cyb_9Y9bAB.YBx_, Qya0xa9K_b.qb, Qya0xa9K_b._ZxZ, Qya0xa9K_b.ZzZ, Qya0xa9K_b.Za_Zy_A, Qya0xa9K_b.QK, Qya0xa9K_b.Yk9, Qya0xa9K_b.bbk9B, Qya0xa9K_b.YK, Qya0xa9K_b.XBzy, Qya0xa9K_b.Yb90990Z, Qya0xa9K_b.YBx_ }
}
