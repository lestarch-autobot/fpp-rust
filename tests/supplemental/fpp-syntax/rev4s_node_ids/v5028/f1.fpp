module M {
dictionary constant c1 = 3
}
struct BBS3 { f5: I16, f4: U32, f1: K.A2, f7: I64, f8: U32, f0: K.A2, f6: F32, f2: I8, f3: I16 }
array A8 = [2] U16
module M {
dictionary constant c10 = M.c1 * 2
}
module K {
enum E11: U8 { K0, K1, K2, K3, K4 }
}
module M {
constant c13 = K.E11.K3
}
port AaP16()
module K {
port P17(ref a0: string size 33, a1: M.S12)
}
module M {
port P18(a0: M.S7)
}
module M {
interface If19 {

}
}
module M {
module N {
interface If23 {
  output port x4o0: M.P18
  sync input port x4i1: [2] P15
  guarded input port x4i2: [2] P15
  guarded input port x4i3: M.P18
  sync input port x4i4: AaP16
  output port x4o5: [6] P15
  output port x4o6: [6] K.P17
  output port x4o7: M.P18
  guarded input port x4i8: [2] M.P18
  guarded input port x4i9: M.P18
  sync input port x4i10: [3] M.P18
  sync input port x4i11: P15
}
}
}
module M {
queued component C25 {
  product get port productGetOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  command recv port cmdIn
  product request port productRequestOut
  product send port productSendOut
  param get port prmGetOut
  text event port textEventOut
  telemetry port tlmOut
  param set port prmSetOut
  event port eventOut
  time get port timeGetOut
  command resp port cmdResponseOut
  guarded input port pi0: AaP16
  output port po1: [1] P15
  async input port pi2: K.P17
  output port po3: [3] K.P17
  async input port pi4: [6] M.P18
  output port po5: [2] M.P18
  output port po6: [1] AaP16
  telemetry ch0: I8
  telemetry ch1: M.S7 id 0x3 update on change
  telemetry ch2: I8 id 0x6
  telemetry ch3: M.N.S4
  telemetry ch4: U64 id 0xC
  event ev0(a0: M.S7, a1: U64) severity activity high format "e {} {}"
  event ev1(a0: M.S7) severity warning low id 0x3 format "e {}"
  event ev2(a0: F64, a1: M.T5) severity diagnostic format "e {} {}"
  sync command cmd0(a0: U8)
  async command cmd1(a0: BBS3, a1: M.S12)
  async command cmd2(a0: K.A2)
  guarded command cmd3(a0: I32)
  sync command cmd4()
  async command cmd5(a0: M.S7)
  async command cmd6()
  sync command cmd7(a0: I32)
  sync command cmd8(a0: bool, a1: A8)
  async command cmd9(a0: F64)
  sync command cmd10(a0: F64)
  async command cmd11(a0: F64)
  param prm0: U16 default 1 id 0x0
  param prm1: I16 default 1
  param prm2: U64 default 1
  param prm3: I8 default 1 id 0x9
  param prm4: U16 default 1 id 0xC
  product record rec0: K.E11
  product record rec1: K.E11 array id 0x3
  product record rec2: K.A2 array id 0x6
  product record rec3: string
  product record rec4: F32 array id 0xC
  product container cont0
  product container cont1 id 0x3
  internal port ip0(a0: bool, a1: BBS3)
}
}
module M {
instance Aai27: M.C25 base id 0x10000 queue size 10
}
instance i28: M.C26 base id 0x20000 queue size 10 stack size 1024 priority 5
module M {
instance i29: M.C25 base id 0x30000 queue size 10
}
module M {
instance i30: M.C25 base id 0x40000 queue size 10
}
module M {
module N {
topology Top33 {
  instance M.Aai27
}
}
}
include "inc.fppi"

