module M {
module N {
type T1 = F64
}
}
module M {
dictionary enum E2 { K0, K1, K2, K3, K4, K5, K6 }
}
module K {
struct S5 { f4: [1] I8, f7: [3] I16, f11: U64, f9: I16, f2: F64, f6: [3] M.N.T1, f10: [3] M.T3, f8: I64, f5: I32, f0: F32, f3: I8, f1: I64 }
}
module K {
array A8 = [M.c4 + 1] bool
}
module M {
module N {
struct S9 { f5: U64, f2: M.E2, f6: bool, f3: U16, f4: I16, f11: F32, f9: [3] I16, f7: [3] I32, f10: U8, f0: I8, f8: U8, f1: M.E2 }
}
}
module M {
array A13 = [M.c4 * 2] I16
}
module M {
type T17 = M.N.T1
}
module M {
module N {
constant c22 = M.E2.K0
}
}
module M {
port P24(a0: M.T3, a1: M.N.T1)
}
module M {
interface If29 {
  guarded input port x2i0: [3] M.P24
}
}
module M {
interface If30 {
  sync input port x3i0: [3] M.P24
  output port x3o1: [1] M.P24
  guarded input port x3i2: [6] M.P24
  import M.If29
}
}
module K {
interface If31 {
  output port x4o0: [1] M.P24
  output port x4o1: [6] M.P24
  output port x4o2: [3] M.P24
  guarded input port x4i3: [1] M.P24
  output port x4o4: M.P24
  output port x4o5: M.P24
  sync input port x4i6: [1] M.P24
  output port x4o7: [3] M.P24
  output port x4o8: [1] M.P24
  sync input port x4i9: [3] M.P24
  guarded input port x4i10: [3] M.P24
  output port x4o11: M.P24
}
}
module M {
interface If32 {
  output port x5o0: M.P24
  sync input port x5i1: M.P24
  guarded input port x5i2: M.P24
  import M.If27
}
}
passive component C35 {
  telemetry port tlmOut
  product send port productSendOut
  param get port prmGetOut
  time get port timeGetOut
  product request port productRequestOut
  param set port prmSetOut
  event port eventOut
  product get port productGetOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  sync product recv port productRecvIn
  command recv port cmdIn
  text event port textEventOut
  guarded input port pi0: M.P24
  sync input port pi1: [2] M.P24
  guarded input port pi2: [6] M.P24
  import K.If31
  telemetry ch0: I64 id 0x0 update on change
  telemetry ch1: string update on change
  telemetry ch2: M.N.T1 id 0x6 update on change
  telemetry ch3: U8 id 0x9 update on change
  telemetry ch4: F64 id 0xC
  telemetry ch5: M.N.S9 update on change
  telemetry ch6: I64 id 0x12
  telemetry ch7: F32 update on change
  telemetry ch8: I16 update on change
  telemetry ch9: bool id 0x1B update on change
  telemetry ch10: U16 id 0x1E
  telemetry ch11: M.N.S21 update on change
  event ev0(a0: F32, a1: M.T3) severity activity high format "e {} {}"
  event ev1() severity activity high id 0x3 format "e"
  event ev2(a0: I64) severity diagnostic id 0x6 format "e {}"
  event ev3(a0: I32) severity warning low id 0x9 format "e {}"
  event ev4() severity warning low format "e"
  event ev5(a0: string, a1: BBT23) severity activity high format "e {} {}"
  event ev6() severity diagnostic format "e"
  event ev7(a0: U64) severity activity high format "e {}"
  event ev8(a0: BBT23, a1: I8) severity diagnostic format "e {} {}"
  guarded command cmd0(a0: K.A7, a1: M.N.T1)
  guarded command cmd1()
  guarded command cmd2(a0: M.N.S21, a1: K.A7)
  sync command cmd3()
  sync command cmd4(a0: I16, a1: M.N.S21)
  param prm0: I8 default 1
  product record rec0: M.N.T1 id 0x0
  product record rec1: I8
  product record rec2: M.T3 array
  product record rec3: M.N.S14 array id 0x9
  product record rec4: F64
  product record rec5: BBT23 array id 0xF
  product record rec6: U64 id 0x12
  product record rec7: I64 id 0x15
  product record rec8: M.N.T1
  product record rec9: M.T3
  product record rec10: F32
  product record rec11: string size 1 array
  product container cont0
  product container cont1 id 0x3
  product container cont2
  product container cont3 id 0x9
  product container cont4 id 0xC
  product container cont5
  product container cont6
  product container cont7 id 0x15
  product container cont8 id 0x18
}
module M {
instance i37: C35 base id 0x20000
}
module M {
module N {
instance i38: M.C34 base id 0x30000 queue size 10
}
}
module K {
instance i39: M.C33 base id 0x40000 queue size 10 stack size 1024 priority 5
}
module K {
instance i40: M.C34 base id 0x50000 queue size 10
}
module M {
instance i41: M.C34 base id 0x60000 queue size 10
}
module M {
instance i44: M.C34 base id 0x90000 queue size 10
}
module M {
module N {
instance i46: M.C33 base id 0xB0000 queue size 10 stack size 1024 priority 5
}
}
module M {
instance i47: M.C33 base id 0xC0000 queue size 10 stack size 1024 priority 5
}
module K {
instance i51: M.C33 base id 0x100000 queue size 10 stack size 1024 priority 5
}
module M {
instance i52: M.C33 base id 0x110000 queue size 10 stack size 1024 priority 5
}
instance i53: M.C33 base id 0x120000 queue size 10 stack size 1024 priority 5
module M {
instance i56: C35 base id 0x150000
}
module M {
module N {
instance i57: M.C33 base id 0x160000 queue size 10 stack size 1024 priority 5
}
}
module M {
module N {
instance i58: M.C34 base id 0x170000 queue size 10
}
}
instance i59: M.C33 base id 0x180000 queue size 10 stack size 1024 priority 5
instance i63: C35 base id 0x1C0000
module M {
module N {
instance i64: M.C34 base id 0x1D0000 queue size 10
}
}
module M {
instance i65: M.C34 base id 0x1E0000 queue size 10
}
module M {
instance i66: C35 base id 0x1F0000
}
module M {
instance i69: M.C34 base id 0x220000 queue size 10
}
