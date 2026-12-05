module M {
dictionary struct BBS1 { f0: bool, f7: U8, f6: U64, f4: I64, f3: [1] U8, f1: F32, f8: [2] U8, f5: U8, f2: F32 }
}
module M {
dictionary enum E4: U8 { K0, K1, K2, K3, K4, K5, K6, K7, K8 }
}
module M {
module N {
constant c6 = K.E3.K1
}
}
module K {
dictionary type T10 = string
}
module M {
struct S12 { f0: U32 }
}
module M {
enum E17: I32 { K0, K1, K2 }
}
module M {
struct S18 { f11: K.T10, f5: I16, f10: [3] U16, f15: I64, f12: [2] F64, f14: M.N.S15, f9: U64, f4: M.S16, f8: I16, f2: U8, f7: U64, f16: U32, f13: F32, f3: U8, f6: [2] U64, f0: F32, f1: [1] U32 }
}
constant c20 = { m2 = 1, m8 = 2.5, m6 = [1,2], m4 = 1, m0 = [1,2], m3 = 2.5, m7 = 2.5, m1 = true, m5 = 1 }
module M {
module N {
port P21(a0: M.S12, a1: U32)
}
}
module M {
port P22()
}
module M {
port P24()
}
interface If25 {
  output port x0o0: [3] M.P23
  output port x0o1: M.N.P21
  sync input port x0i2: [6] M.P24
  output port x0o3: [3] M.P22
  output port x0o4: M.N.P21
  sync input port x0i2: [6] M.P24
  guarded input port x0i5: [6] M.P24
  output port x0o6: [2] M.P24
  output port x0o7: M.P23
  sync input port x0i8: [3] M.P22
}
module M {
queued component C26 {
  telemetry port tlmOut
  command recv port cmdIn
  sync product recv port productRecvIn
  product send port productSendOut
  product get port productGetOut
  time get port timeGetOut
  command reg port cmdRegOut
  param get port prmGetOut
  param set port prmSetOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  product request port productRequestOut
  output port po0: M.P24
  sync input port pi1: M.N.P21
  sync input port pi2: [6] M.P22
  output port po3: [6] M.P22
  sync input port pi4: M.P22
  guarded input port pi5: M.P24
  output port po6: M.N.P21
  output port po7: M.N.P21
  output port po8: [3] M.P24
  import If25
  async command NOP
  telemetry ch0: M.S16 id 0x0
  telemetry ch1: F32 id 0x3 update on change
  telemetry ch2: M.E17 id 0x6 update on change
  telemetry ch3: M.N.E8 update on change
  event ev0(a0: M.N.S2, a1: M.S16) severity warning low format "e {} {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: U8) severity warning low format "e {}"
  event ev3() severity diagnostic format "e"
  event ev4() severity activity high format "e"
  event ev5(a0: K.T10, a1: U32) severity diagnostic format "e {} {}"
  event ev6() severity diagnostic id 0x12 format "e"
  event ev7() severity diagnostic id 0x15 format "e"
  event ev8() severity activity high id 0x18 format "e"
  sync command cmd0(a0: F64)
  guarded command cmd1(a0: F32, a1: M.S9)
  guarded command cmd2(a0: I8, a1: I64)
  guarded command cmd3(a0: M.S18, a1: M.E4)
  async command cmd4()
  param prm0: I32 default 1 id 0x0
  param prm1: I32 default 1 id 0x3
  param prm2: F32 default 1
  param prm3: I64 default 1 id 0x9
  param prm4: U16 default 1
  product record rec0: bool
  product record rec1: U64 id 0x3
  product record rec2: I16
  product record rec3: bool array
  product container cont0 id 0x0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4
  product container cont5
  product container cont6 id 0x12
  product container cont7 id 0x15
  product container cont8
  internal port ip0()
  internal port ip1()
  internal port ip2(a0: K.A14)
  internal port ip3()
  internal port ip4(a0: M.BBS1, a1: U16)
  internal port ip5(a0: string size 39, a1: M.N.S15)
  internal port ip6(a0: M.BBA7)
  internal port ip7()
  internal port ip8(a0: M.S9, a1: M.N.E8)
}
}
module M {
module N {
instance i28: M.C27 base id 0x10000 queue size 10 stack size 1024 priority 5
}
}
module M {
deployment topology BBTop29 {
  instance M.N.i28
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  param connections instance Fx.prmDb
}
}
