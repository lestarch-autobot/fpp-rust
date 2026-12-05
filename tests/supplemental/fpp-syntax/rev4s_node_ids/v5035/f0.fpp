module K {
constant c5 = 1.5
}
port P14(a0: I8, a1: T7)
module K {
interface If16 {
  sync input port x0i0: P14
  guarded input port x0i1: [3] P14
  output port x0o2: [2] P14
  output port x0o3: [2] P13
  output port x0o4: P14
  output port x0o5: [2] P13
  output port x0o6: P13
  guarded input port x0i7: [3] P14
  output port x0o8: P13
}
}
module M {
module N {
passive component C18 {
  param get port prmGetOut
  command reg port cmdRegOut
  text event port textEventOut
  product send port productSendOut
  time get port timeGetOut
  command resp port cmdResponseOut
  command recv port cmdIn
  event port eventOut
  product request port productRequestOut
  sync product recv port productRecvIn
  param set port prmSetOut
  telemetry port tlmOut
  product get port productGetOut
  guarded input port pi0: P13
  guarded input port pi1: [3] P14
  guarded input port pi2: [3] P14
  guarded input port pi3: [3] P14
  output port po4: [1] P13
  guarded input port pi5: [1] P14
  guarded input port pi6: [3] P14
  output port po7: [6] P14
  guarded input port pi8: P13
  import K.If16
  telemetry ch0: K.T6
  telemetry ch1: T7 update on change
  telemetry ch2: I32 update on change
  telemetry ch3: F64
  telemetry ch4: F64
  telemetry ch5: S8
  telemetry ch6: U16 id 0x12
  telemetry ch7: I16
  telemetry ch8: I64
  telemetry ch9: I16 update on change
  telemetry ch10: F32 id 0x1E
  telemetry ch11: M.BBT10 update on change
  event ev0(a0: F64, a1: S8) severity diagnostic id 0x0 format "e {} {}"
  event ev1(a0: string size 3, a1: I16) severity diagnostic format "e {} {}"
  event ev2() severity activity high format "e"
  event ev3(a0: I8) severity diagnostic id 0x9 format "e {}"
  event ev4(a0: M.BBT10, a1: K.T6) severity activity high format "e {} {}"
  event ev5(a0: M.N.S12, a1: M.N.S12) severity diagnostic id 0xF format "e {} {}"
  event ev6(a0: M.BBT10, a1: I16) severity diagnostic format "e {} {}"
  event ev7(a0: F32) severity activity high id 0x15 format "e {}"
  event ev8(a0: M.BBT10) severity activity high format "e {}"
  sync command cmd0(a0: M.BBT10, a1: T7)
  guarded command cmd1()
  sync command cmd2(a0: M.N.S12)
  sync command cmd3(a0: U32, a1: bool)
  sync command cmd4(a0: F64)
  guarded command cmd5(a0: I8, a1: M.N.S12)
  sync command cmd6()
  sync command cmd7(a0: U8)
  guarded command cmd8(a0: K.T6)
  sync command cmd9()
  sync command cmd10(a0: U16, a1: T7)
  guarded command cmd11(a0: M.BBT10)
  guarded command cmd12(a0: U8)
  sync command cmd13(a0: I64, a1: M.BBT10)
  sync command cmd14(a0: I16)
  guarded command cmd15(a0: M.BBT10)
  guarded command cmd16(a0: string size 39)
  guarded command cmd17()
  sync command cmd18(a0: S8)
  guarded command cmd19(a0: K.T6, a1: T7)
  sync command cmd20(a0: bool)
  guarded command cmd21(a0: K.T6, a1: string size 28)
  sync command cmd22(a0: string)
  guarded command cmd23()
  guarded command cmd24(a0: M.N.S12, a1: M.N.S12)
  sync command cmd25()
  sync command cmd26(a0: F64, a1: M.BBT10)
  sync command cmd27(a0: string)
  guarded command cmd28()
  sync command cmd29(a0: I16)
  sync command cmd30()
  guarded command cmd31()
  sync command cmd32()
  sync command cmd33(a0: M.N.S12, a1: S8)
  param prm0: U64 default 1 id 0x0
  param prm1: F32 default 1
  product record rec0: U32
  product record rec1: I8
  product record rec2: I16
  product record rec3: I32
  product record rec4: U8
  product record rec5: U64 array
  product record rec6: U64
  product record rec7: M.BBT10
  product record rec8: I8
  product container cont0
  product container cont1
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
}
}
}
module M {
deployment topology Top25 {
  instance K.i21
  instance i24
  instance i22
  instance M.Aai23
  instance i20
  instance Fx.cmdDisp
  instance Fx.evLog
  instance Fx.txtLog
  instance Fx.tlmDb
  instance Fx.prmDb
  instance Fx.timeSrc
  instance Fx.hlth
  connections G0 {
    i20.po4 -> i24.pi0[0]
    i22.po7 -> i24.pi5
  }
  connections G1 {
    i22.x0o2 -> i20.x0i7[2]
    M.Aai23.x0o5 -> M.Aai23.pi0[0]
    i24.x0o6 -> i20.pi0[0]
    M.Aai23.x0o6 -> M.Aai23.pi0[0]
  }
}
}
