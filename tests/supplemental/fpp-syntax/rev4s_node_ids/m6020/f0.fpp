module M {
struct BBS2 { f3: [1] I16, f30: M.BBS1, f2: U32, f14: [2] I8, f33: I32, f15: [1] M.BBS1, f20: F32, f12: U16, f27: [1] I32, f22: U64, f32: U64, f0: U8, f28: M.BBS1, f23: [2] I32, f18: I64, f10: U64, f7: I64, f26: I32, f21: M.BBS1, f1: [1] string size 12, f17: M.BBS1, f13: M.BBS1, f5: I16, f29: [3] U32, f9: I8, f31: I16, f8: M.BBS1, f4: I8, f11: [2] F64, f16: [2] U32, f6: I32, f19: U16, f25: M.BBS1, f24: F64 }
}
module M {
constant c7 = [0, 1, 2, 3]
}
module M {
port P10()
}
include "inc.fppi"
module M {
interface If15 {
  output port x0o0: P9
  output port x0o1: [2] M.P12
  output port x0o2: [3] P9
  guarded input port x0i3: [2] M.P10
  sync input port x0i4: M.P10
  output port x0o5: [6] M.P11
  guarded input port x0i6: [3] M.P11
  guarded input port x0i7: P9
  sync input port x0i8: M.P11
  guarded input port x0i9: [1] M.P11
  output port x0o10: [2] M.P12
  output port x0o11: [6] M.P11
}
}
module M {
passive component C19 {
  command recv port cmdIn
  product send port productSendOut
  command resp port cmdResponseOut
  time get port timeGetOut
  event port eventOut
  param get port prmGetOut
  sync product recv port productRecvIn
  command reg port cmdRegOut
  telemetry port tlmOut
  product request port productRequestOut
  product get port productGetOut
  param set port prmSetOut
  text event port textEventOut
  event ev3(a0: M.N.S3, a1: M.N.S3) severity warning low format "e {} {}"
  product record rec12: I8
  product record rec13: M.N.S3
  product record rec15: I64 array
  product record rec2: M.N.S3 array
  guarded input port pi0: [6] M.P10
  event ev0(a0: M.N.S3) severity diagnostic format "e {}"
  product container cont1
  product container cont2
  telemetry ch0: I32
  telemetry ch4: bool update on change
  guarded input port pi3: M.P10
  sync command cmd0()
  output port po5: [2] M.P12
  product record rec8: M.A6 array
  product record rec10: I8 array
  param prm0: U64 default 1
  product record rec16: M.A6 array
  guarded command cmd1(a0: M.BBS1)
  output port po2: [1] M.P12
  telemetry ch2: M.BBA8 update on change
  product record rec3: string size 24
  telemetry ch1: I64 update on change
  product record rec14: F64
  sync input port pi1: [6] P9
  param prm5: I32 default 1
  telemetry ch5: F32
  param prm4: I8 default 1
  event ev1() severity activity high format "e"
  product container cont4
  sync command cmd2(a0: I8, a1: M.A6)
  product container cont3
  product record rec5: I32
  product record rec4: M.BBS1
  param prm1: U32 default 1
  event ev4(a0: M.BBS2, a1: M.BBS2) severity warning low format "e {} {}"
  product record rec7: M.BBA8
  product container cont0
  guarded command cmd3()
  event ev2(a0: M.N.S3, a1: M.BBS1) severity warning low format "e {} {}"
  param prm2: U64 default 1
  product container cont5
  event ev5(a0: M.BBS2) severity activity high format "e {}"
  telemetry ch3: M.A4 update on change
  guarded command cmd4()
  sync command cmd5(a0: M.BBA8, a1: M.BBS2)
  product record rec0: M.BBS1
  product record rec11: F32
  param prm3: I8 default 1
  product record rec9: M.BBS2
  output port po4: [6] M.P12
  product record rec1: M.N.S3
  product record rec6: M.BBS1
}
}
