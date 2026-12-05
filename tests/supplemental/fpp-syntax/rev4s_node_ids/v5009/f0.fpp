interface If16 {
  guarded input port x1i0: P14
  guarded input port x1i1: [2] P14
  guarded input port x1i2: P14
  output port x1o3: [2] P14
  output port x1o4: P14
  output port x1o5: [3] P14
}
module M {
dictionary struct S1 { f0: I8, f1: U16, f2: F64 }
}
include "inc.fppi"
module M {
topology Top26 {
  instance i19
  instance K.i22
  instance BBi23
  instance M.i21
  instance M.N.i20
  connections G0 {
    M.i21.po2 -> i19.pi17
    BBi23.po27 -> i19.pi19
    BBi23.po27[1] -> i19.pi16
    BBi23.po15[0] -> M.N.i20.pi12
  }
  connections G1 {
    K.i22.po16 -> BBi23.pi19[0]
    BBi23.po5 -> BBi23.pi32[0]
    i19.x1o3 -> K.i22.pi7[0]
    M.N.i20.po9[0] -> BBi23.x1i0[0]
    BBi23.po27 -> BBi23.pi17
  }
  connections G2 {
    i19.po27 -> BBi23.pi10[0]
    K.i22.po4 -> K.i22.pi0
    M.i21.po6 -> M.i21.pi10
    M.N.i20.po9 -> K.i22.pi14[0]
    M.N.i20.po2 -> i19.pi28
    BBi23.po13 -> M.i21.pi1
    i19.po21 -> K.i22.pi3[2]
  }
  connections G3 {
    M.i21.po13[0] -> BBi23.pi17[0]
    i19.po1 -> BBi23.pi9
    BBi23.po12 -> i19.pi8[0]
  }
  connections G4 {
    M.N.i20.po16[0] -> BBi23.pi17
    K.i22.po9 -> i19.pi2
    BBi23.po13 -> i19.pi0
    M.N.i20.po4[0] -> BBi23.pi3
    K.i22.po6 -> M.N.i20.pi12[0]
    M.i21.po4 -> i19.pi32[0]
    M.i21.po6[1] -> M.i21.pi10[0]
    i19.po27 -> i19.pi0
    K.i22.po5[0] -> BBi23.pi0
    BBi23.po29 -> K.i22.pi10
    i19.x1o5[0] -> BBi23.pi3[1]
    M.i21.po5 -> i19.pi28[5]
    M.N.i20.po13[0] -> K.i22.pi3
    M.N.i20.po13 -> K.i22.pi0[3]
    i19.x1o5[1] -> BBi23.pi4
    K.i22.po6[1] -> M.i21.pi3
    i19.po21 -> BBi23.pi22
    K.i22.po2[0] -> i19.x1i0[0]
    K.i22.po6[2] -> BBi23.x1i2[0]
  }
  connections G5 {
    M.N.i20.po6[0] -> M.N.i20.pi0
    i19.po11[0] -> M.i21.pi3
    K.i22.po13 -> BBi23.pi22[0]
    M.i21.po9[0] -> i19.pi18[0]
    i19.po29 -> BBi23.pi9[2]
    i19.po15 -> M.i21.pi0[5]
    i19.po30[0] -> i19.pi2[0]
    M.i21.po16 -> i19.pi28
    BBi23.po30[0] -> K.i22.pi3
    K.i22.po13 -> i19.pi25
    BBi23.po29[1] -> K.i22.pi0
    M.N.i20.po5 -> BBi23.pi0
    BBi23.x1o4[0] -> M.N.i20.pi0[4]
    BBi23.x1o3 -> i19.pi2
    BBi23.x1o3 -> i19.pi4[0]
    M.N.i20.po6 -> BBi23.pi9
    i19.x1o5[2] -> K.i22.pi15
    M.i21.po9 -> M.i21.pi3[0]
    K.i22.po9[1] -> i19.pi9
    i19.po26[0] -> BBi23.pi24
    M.N.i20.po6 -> K.i22.pi7[0]
  }
}
}
module M {
passive component C17 {
  time get port timeGetOut
  event port eventOut
  telemetry port tlmOut
  product send port productSendOut
  product request port productRequestOut
  product get port productGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  text event port textEventOut
  command resp port cmdResponseOut
  command recv port cmdIn
  param get port prmGetOut
  sync product recv port productRecvIn
  telemetry ch0: U64
  sync command cmd14(a0: M.T9)
  sync command cmd20(a0: M.N.T11)
  guarded input port pi11: P14
  param prm11: U32 default 1
  param prm12: U64 default 1
  telemetry ch8: M.A10 update on change
  param prm16: U8 default 1
  param prm10: U16 default 1
  guarded command cmd21(a0: M.A5, a1: U64)
  sync command cmd9(a0: U64)
  event ev3() severity activity high format "e"
  param prm6: U64 default 1
  sync command cmd1(a0: M.A5)
  sync command cmd30()
  param prm14: F64 default 1
  telemetry ch6: U64
  guarded command cmd11(a0: U16)
  event ev0() severity warning low format "e"
  sync command cmd31()
  telemetry ch4: I8 update on change
  guarded command cmd13()
  output port po9: [2] P14
  param prm2: U8 default 1
  guarded command cmd26(a0: U64)
  output port po6: [3] P14
  sync command cmd6()
  param prm15: I16 default 1
  param prm13: I64 default 1
  telemetry ch3: M.N.T11
  event ev5(a0: M.E6) severity warning low format "e {}"
  sync command cmd29(a0: U8)
  guarded command cmd18(a0: S13, a1: M.S4)
  sync command cmd24(a0: F32, a1: M.N.T11)
  product container cont0
  event ev12(a0: bool, a1: U8) severity warning low format "e {} {}"
  event ev1() severity warning low format "e"
  sync input port pi14: [2] P14
  event ev4(a0: M.S1) severity diagnostic format "e {}"
  guarded input port pi10: [2] P14
  sync input port pi0: [6] P14
  sync command cmd19(a0: bool)
  guarded command cmd27(a0: bool, a1: M.E6)
  event ev14() severity activity high format "e"
  output port po4: P14
  param prm5: I32 default 1
  guarded command cmd5(a0: I32, a1: U32)
  event ev16() severity warning low format "e"
  guarded input port pi15: [3] P14
  param prm0: U64 default 1
  guarded command cmd28(a0: M.A10)
  sync command cmd16()
  param prm4: U32 default 1
  output port po16: P14
  event ev9(a0: M.A5) severity warning low format "e {}"
  event ev2(a0: M.T9) severity activity high format "e {}"
  output port po13: [2] P14
  output port po2: [1] P14
  param prm7: U8 default 1
  guarded input port pi7: P14
  guarded command cmd7()
  event ev7(a0: M.N.T11) severity activity high format "e {}"
  sync input port pi12: [6] P14
  guarded command cmd4()
  product record rec0: M.S1
  guarded command cmd22(a0: I16, a1: I32)
  guarded command cmd12(a0: U8, a1: U64)
  product record rec1: I8
  event ev15() severity diagnostic format "e"
  telemetry ch5: I8 update on change
  telemetry ch7: bool
  event ev10(a0: U32, a1: M.N.T11) severity activity high format "e {} {}"
  guarded command cmd8()
  sync input port pi1: [2] P14
  sync command cmd23(a0: bool)
  event ev11(a0: bool, a1: I32) severity diagnostic format "e {} {}"
  param prm3: U16 default 1
  guarded input port pi8: [1] P14
  guarded command cmd2(a0: M.E6)
  telemetry ch1: I16 update on change
  telemetry ch2: M.A10
  event ev8(a0: M.N.T8, a1: U32) severity diagnostic format "e {} {}"
  sync command cmd32(a0: I8, a1: U32)
  guarded command cmd3()
  param prm1: I32 default 1
  event ev6(a0: M.S4, a1: M.A10) severity warning low format "e {} {}"
  param prm9: I16 default 1
  output port po5: P14
  guarded command cmd25(a0: M.S4)
  sync input port pi3: [3] P14
  sync command cmd10(a0: S13, a1: M.T7)
  sync command cmd0()
  param prm8: I64 default 1
  event ev13(a0: M.E6) severity activity high format "e {}"
  sync command cmd17(a0: I32, a1: bool)
  guarded command cmd15(a0: bool)
}
}
module M {
topology Top25 {
  instance M.N.i20
  instance K.i22
  instance M.i21
  instance i19
  instance BBi23
  connections G0 {
    i19.po6 -> i19.pi3
    M.N.i20.po16[0] -> M.i21.pi12
    K.i22.po9[0] -> i19.pi0
    M.i21.po2 -> i19.pi23[0]
    K.i22.po9[1] -> M.i21.pi14
    K.i22.po2 -> i19.pi32
  }
  connections G1 {
    K.i22.po4[0] -> BBi23.pi23
    M.N.i20.po2[0] -> K.i22.pi12[5]
    i19.x1o5 -> BBi23.pi19[0]
    M.i21.po9[0] -> M.i21.pi15
    K.i22.po5 -> BBi23.pi4
    M.i21.po4 -> M.i21.pi11
  }
  connections G2 {
    K.i22.po6 -> i19.pi20[0]
    M.i21.po6 -> M.i21.pi12[0]
    M.i21.po16[0] -> i19.pi17[0]
    M.i21.po6 -> i19.pi9
    i19.po26 -> BBi23.pi0[0]
  }
  connections G3 {
    M.i21.po9 -> BBi23.pi0
    K.i22.po6 -> BBi23.x1i2[0]
  }
  connections G4 {
    i19.po7[0] -> K.i22.pi7
    BBi23.po21[0] -> BBi23.pi28
    BBi23.po30 -> M.i21.pi3
    BBi23.po13 -> K.i22.pi8
    M.N.i20.po4 -> K.i22.pi14
  }
}
}
instance i19: M.C18 base id 0x10000
module M {
dictionary array A5 = [5] M.S4
}
