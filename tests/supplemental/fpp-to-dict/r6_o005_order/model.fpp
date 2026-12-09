module M {
enum E { YkYKYy, Q, qyab, b9KB0_, bBaYB0zbKk }
struct S { _kk: U8, bxx: U8, qba: U8, akBb: U8, cZB_y: U8 }
array XYB = [2] U8
dictionary type _aZ0b = U16
dictionary type cAZzK = U16
dictionary array ayYZAzZKz9 = [2] U8
array Z99 = [2] string
dictionary constant XZ_Z_zk9 = 1
dictionary constant bYkkZKza0A = -0x10
dictionary constant X_xZbZ = -0x10
dictionary constant YAzyZzbkA = true
dictionary constant c9bYa = 1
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
  async command XZKz9y0bay
  async command aZKBbYxb
  async command _b
  async command _baK0z
  async command cxKb_99Y
  event Zzz90bA0 severity activity high format "x"
  event Qy9 severity activity high format "x"
  event ZA9 severity activity high format "x"
  event Yk_K_ZAkk severity activity high format "x"
  event ZyakzZ_Yyz severity activity high format "x"
  telemetry qkYYz: M.S
  telemetry ZxK: M.S
  telemetry a_kzZyz9: M.S
  telemetry YyykZZzyZ: M.S
  telemetry _KbKKY: M.S
  param qZ_b_b: U8
  param XK9zYA: U8
  param _xk: U8
  param Qzx_kKy: U8
  param Y: U8
  product record Xx9: M.E
  product record ckyb: M.E
  product record aBbabAZb: M.E
  product record q_a0: M.E
  product record q0yxAx: M.E
  product container XYZa
  product container ZzK0KAY
  product container Qa_xzA
  product container Y_ZxzZKb0
  product container _y_Z9bbx0x

}
instance qbxA: C base id 65536 queue size 10 stack size 1024 priority 1
instance Z: C base id 131072 queue size 10 stack size 1024 priority 1
instance _Z: C base id 196608 queue size 10 stack size 1024 priority 1
instance QZy: C base id 262144 queue size 10 stack size 1024 priority 1
instance _0B9z9Y: C base id 327680 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance _Z
  instance Z
  instance qbxA
  instance _0B9z9Y
  instance QZy
  telemetry packets _xYYyy9KK0 {
    packet Yz0aZz9z group 4 { _0B9z9Y._KbKKY, QZy.qkYYz, _Z.ZxK, qbxA.a_kzZyz9 }
    packet caAyx9Bz group 3 { QZy.a_kzZyz9, QZy.qkYYz }
    packet aK0 group 0 { qbxA._KbKKY, Z.qkYYz }
    packet a__zB9ka group 1 { QZy.YyykZZzyZ, _Z._KbKKY }
    packet XzKbYzz9 group 3 {  }
  } omit { _Z.qkYYz, _Z.a_kzZyz9, _Z.YyykZZzyZ, Z.ZxK, Z.a_kzZyz9, Z.YyykZZzyZ, Z._KbKKY, qbxA.qkYYz, qbxA.ZxK, qbxA.YyykZZzyZ, _0B9z9Y.qkYYz, _0B9z9Y.ZxK, _0B9z9Y.a_kzZyz9, _0B9z9Y.YyykZZzyZ, QZy.ZxK, QZy._KbKKY }
  telemetry packets qyKYBz9 {
    packet Yz0aZz9z group 4 { _0B9z9Y._KbKKY, QZy.qkYYz, _Z.ZxK, qbxA.a_kzZyz9 }
    packet caAyx9Bz group 3 { QZy.a_kzZyz9, QZy.qkYYz }
    packet aK0 group 0 { qbxA._KbKKY, Z.qkYYz }
    packet a__zB9ka group 1 { QZy.YyykZZzyZ, _Z._KbKKY }
    packet XzKbYzz9 group 3 {  }
  } omit { _Z.qkYYz, _Z.a_kzZyz9, _Z.YyykZZzyZ, Z.ZxK, Z.a_kzZyz9, Z.YyykZZzyZ, Z._KbKKY, qbxA.qkYYz, qbxA.ZxK, qbxA.YyykZZzyZ, _0B9z9Y.qkYYz, _0B9z9Y.ZxK, _0B9z9Y.a_kzZyz9, _0B9z9Y.YyykZZzyZ, QZy.ZxK, QZy._KbKKY }
  telemetry packets bKaYk {
    packet Yz0aZz9z group 4 { _0B9z9Y._KbKKY, QZy.qkYYz, _Z.ZxK, qbxA.a_kzZyz9 }
    packet caAyx9Bz group 3 { QZy.a_kzZyz9, QZy.qkYYz }
    packet aK0 group 0 { qbxA._KbKKY, Z.qkYYz }
    packet a__zB9ka group 1 { QZy.YyykZZzyZ, _Z._KbKKY }
    packet XzKbYzz9 group 3 {  }
  } omit { _Z.qkYYz, _Z.a_kzZyz9, _Z.YyykZZzyZ, Z.ZxK, Z.a_kzZyz9, Z.YyykZZzyZ, Z._KbKKY, qbxA.qkYYz, qbxA.ZxK, qbxA.YyykZZzyZ, _0B9z9Y.qkYYz, _0B9z9Y.ZxK, _0B9z9Y.a_kzZyz9, _0B9z9Y.YyykZZzyZ, QZy.ZxK, QZy._KbKKY }
  telemetry packets _zyk9zbb9Y {
    packet Yz0aZz9z group 4 { _0B9z9Y._KbKKY, QZy.qkYYz, _Z.ZxK, qbxA.a_kzZyz9 }
    packet caAyx9Bz group 3 { QZy.a_kzZyz9, QZy.qkYYz }
    packet aK0 group 0 { qbxA._KbKKY, Z.qkYYz }
    packet a__zB9ka group 1 { QZy.YyykZZzyZ, _Z._KbKKY }
    packet XzKbYzz9 group 3 {  }
  } omit { _Z.qkYYz, _Z.a_kzZyz9, _Z.YyykZZzyZ, Z.ZxK, Z.a_kzZyz9, Z.YyykZZzyZ, Z._KbKKY, qbxA.qkYYz, qbxA.ZxK, qbxA.YyykZZzyZ, _0B9z9Y.qkYYz, _0B9z9Y.ZxK, _0B9z9Y.a_kzZyz9, _0B9z9Y.YyykZZzyZ, QZy.ZxK, QZy._KbKKY }
  telemetry packets QZ_b0x_k {
    packet Yz0aZz9z group 4 { _0B9z9Y._KbKKY, QZy.qkYYz, _Z.ZxK, qbxA.a_kzZyz9 }
    packet caAyx9Bz group 3 { QZy.a_kzZyz9, QZy.qkYYz }
    packet aK0 group 0 { qbxA._KbKKY, Z.qkYYz }
    packet a__zB9ka group 1 { QZy.YyykZZzyZ, _Z._KbKKY }
    packet XzKbYzz9 group 3 {  }
  } omit { _Z.qkYYz, _Z.a_kzZyz9, _Z.YyykZZzyZ, Z.ZxK, Z.a_kzZyz9, Z.YyykZZzyZ, Z._KbKKY, qbxA.qkYYz, qbxA.ZxK, qbxA.YyykZZzyZ, _0B9z9Y.qkYYz, _0B9z9Y.ZxK, _0B9z9Y.a_kzZyz9, _0B9z9Y.YyykZZzyZ, QZy.ZxK, QZy._KbKKY }
}
