module M {
module N {
constant c7 = 3
}
}
module K {
constant c15 = { m14 = 1, m27 = 1, m24 = 2.5, m19 = 2.5, m18 = "s", m30 = 1, m28 = 1, m5 = [1,2], m16 = true, m9 = "s", m13 = "s", m25 = [1,2], m29 = 2.5, m10 = 2.5, m17 = [1,2], m31 = true, m20 = 2.5, m6 = { a = 1, b = 2, c = 3, d = 4, e = 5, f = 6 }, m15 = true, m1 = 2.5, m8 = true, m0 = 2.5, m12 = 1, m21 = 1, m7 = true, m11 = 1, m26 = [1,2], m22 = 2.5, m33 = [1,2], m32 = [1,2], m23 = true, m3 = 2.5, m4 = true, m2 = "s" }
}
module M {
enum E16: U8 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
dictionary enum E19: I32 { K0, K1, K2, K3, K4, K5, K6 }
}
module M {
module N {
port P24()
}
}
module M {
interface If28 {
  import M.If27
}
}
active component C29 {
  event port eventOut
  time get port timeGetOut
  sync product recv port productRecvIn
  product send port productSendOut
  param set port prmSetOut
  command recv port cmdIn
  telemetry port tlmOut
  text event port textEventOut
  param get port prmGetOut
  command reg port cmdRegOut
  product get port productGetOut
  product request port productRequestOut
  command resp port cmdResponseOut
  async input port pi0: [6] M.BBP26
  output port po1: [3] M.P25
  async input port pi2: [6] M.P22
  output port po3: [3] M.P22
  output port po4: [3] AaP21
  output port po5: AaP21
  output port po6: [1] M.P22
  async input port pi7: [2] M.N.P24
  output port po8: M.BBP26
  telemetry ch0: I16 id 0x0
  telemetry ch1: I64
  telemetry ch2: F32 id 0x6
  telemetry ch3: M.N.S3 id 0x9
  telemetry ch4: S13 id 0xC update on change
  telemetry ch5: F64 id 0xF
  telemetry ch6: M.N.E10 id 0x12 update on change
  async command cmd0()
  param prm0: U32 default 1
  param prm1: I64 default 1 id 0x3
  param prm2: U64 default 1
  param prm3: U16 default 1
  param prm4: I32 default 1
  param prm5: U32 default 1
  param prm6: U32 default 1 id 0x12
  product record rec0: M.S8 array
  product record rec1: I16 array id 0x3
  product record rec2: I64
  product record rec3: I8 id 0x9
  product record rec4: U32
  product record rec5: bool
  product record rec6: U8 id 0x12
  product record rec7: M.S18 array
  product record rec8: string size 23
  product record rec9: S13 array
  product record rec10: K.E19 array id 0x1E
  product record rec11: F32 id 0x21
  product record rec12: K.E19 id 0x24
  product record rec13: M.S18
  product record rec14: A9 id 0x2A
  product record rec15: string array id 0x2D
  product record rec16: M.N.S3
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
}
module M {
module N {
instance i32: C29 base id 0x30000 queue size 10 stack size 1024 priority 5
}
}
