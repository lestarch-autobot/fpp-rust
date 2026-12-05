dictionary constant f1 = 1e400
dictionary constant f2 = -1e400
dictionary constant f3 = 1e400 - 1e400
dictionary constant f4 = -0.0
dictionary constant f5 = 5e-324
dictionary constant f6 = 2.2250738585072014e-308
dictionary constant f7 = 1e21
dictionary constant f8 = 1e-5
dictionary constant f9 = 123456789.0
dictionary constant f10 = 1e7
dictionary constant f11 = 9999999.999999998
dictionary constant f12 = 0.001
dictionary constant f13 = 0.0009999999999999998
dictionary constant f14 = 9007199254740993.0
dictionary constant f15 = 1.7976931348623157e308
dictionary constant f16 = 4.9e-324
dictionary constant f17 = 0.1 + 0.2
dictionary constant f18 = 1.0 / 3
dictionary constant f19 = 2e-3
dictionary constant f20 = 1.0E22
dictionary constant f21 = 1e23
dictionary constant f22 = 100.0
dictionary constant f23 = 3 * 0.1
dictionary constant f24 = 1e-400
dictionary constant f25 = -1e-400
dictionary constant f26 = 0x10 * 1.5
dictionary constant f27 = 1.0e-3
dictionary constant f28 = 12345678901234567890.0
dictionary constant f29 = 0.000123
dictionary constant f30 = 8.41e21
dictionary constant f31 = 2.0e-3
dictionary constant f32 = 1.0E-4
dictionary constant f33 = .5
dictionary constant f34 = 5.
dictionary constant i1 = 18446744073709551615
dictionary constant i2 = 18446744073709551616
dictionary constant i3 = -9223372036854775808
dictionary constant i4 = -9223372036854775809
dictionary constant i5 = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
dictionary constant i6 = -0
dictionary constant i7 = 1 - 1
dictionary constant i8 = 123456789012345678901234567890123456789012345678901234567890 * 123456789012345678901234567890123456789012345678901234567890
dictionary constant i9 = 7 / 2
dictionary constant i10 = -7 / 2
dictionary constant i11 = 0x7fffffff + 1
dictionary constant i12 = 00012
array AF = [3] F32 default [ 0.1, 1e40, 16777217 ]
array AD = [3] F64 default [ 0.1, 1e40, 16777217 ]
array AI = [2] I8 default [ -128, 127 ]
array AU = [2] U64 default [ 0, 18446744073709551615 ]
struct SF { x: F32, y: F64, z: [2] F32 } default { x = 3.4028236e38, y = 1e-320, z = 1.17549435e-38 }
enum E64: U64 { A = 18446744073709551615, B = 0 }
enum EI: I64 { A = -9223372036854775808, B = 9223372036854775807 } default B
enum E8: I8 { A = -128 }
active component C {
  include "comp_ports.inc"
  telemetry tf: AF
  telemetry td: AD
  telemetry ti: AI
  telemetry tu: AU
  telemetry ts: SF
  telemetry te: E64
  telemetry tei: EI
  telemetry te8: E8
  telemetry tl: F32 low { red -1e39, orange -0.1 } high { yellow 16777217 }
  telemetry tl2: F64 low { red -1e39, orange -0.1 } high { yellow 16777217 }
  telemetry tl3: U64 high { red 18446744073709551615 }
  telemetry tl4: I8 low { red -128 } high { red 1.5 }
  param pf: F32 default 0.1
  param pd: F64 default 0.1
  param pf2: F32 default 1
  param pi: U8 default 1.9
  param pe: EI default EI.A
  param pb: bool default true
  param pu: U64 default 18446744073709551615
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
