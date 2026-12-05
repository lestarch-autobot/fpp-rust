@ ünïcödé annotation 😀 "quoted" \back	tab
dictionary constant C_STR = "a\"b\\c\nd é 😀 \u0001 </script> \q"
dictionary constant C_ML = """
  multi "line"
    indented \" x
  """
dictionary constant C_BIG = 123456789012345678901234567890
dictionary constant C_NEG = -9223372036854775809
dictionary constant C_F1 = 1e308 * 10
dictionary constant C_F2 = -1e308 * 10
dictionary constant C_F3 = -0.0
dictionary constant C_F4 = 5e-324
dictionary constant C_F5 = 1e-7
dictionary constant C_F6 = 1.0e7
dictionary constant C_F7 = 123456789.125
dictionary constant C_F8 = 0.001
dictionary constant C_F9 = 9007199254740993.0
dictionary constant C_F10 = 1e23
dictionary constant C_F11 = 2.2250738585072014e-308
dictionary constant C_F12 = 1.7976931348623157e308
dictionary constant C_F13 = 4.35
dictionary constant C_F14 = 0.1 + 0.2
dictionary constant C_F15 = 1 / 3.0
dictionary constant C_F16 = 1e999
dictionary constant C_F17 = 1e-999
dictionary constant C_F18 = 0x10 + 1.5
dictionary constant C_B = true
dictionary constant C_E = E.B
enum E { A, B, C }
dictionary constant C_F19 = 100.0
dictionary constant C_F20 = 1e21
dictionary constant C_F21 = 1e22
dictionary constant C_F22 = 123456.7e-10
dictionary constant C_F23 = 0.5e-323
dictionary constant C_F24 = 2e-323 / 3
dictionary constant C_F25 = 1.0e-3
dictionary constant C_F26 = 9.999999999999999e22
dictionary constant C_F27 = 1e308 * 10 - 1e308 * 10
dictionary constant C_F28 = 0.0 * -1
dictionary constant C_F29 = -(0.0)
dictionary constant C_F30 = 1.0E+2
dictionary constant C_F31 = .5
dictionary constant C_F32 = 5.
dictionary constant C_F33 = 18446744073709551615.0
dictionary constant C_F34 = 18446744073709551616 * 1.0
dictionary constant C_I1 = 18446744073709551615
dictionary constant C_I2 = 18446744073709551616
dictionary constant C_I3 = -9223372036854775808
dictionary constant C_I4 = 0xFFFFFFFFFFFFFFFFFFFFFFFF
dictionary constant C_I5 = -0
dictionary constant C_I6 = 7 / 2
dictionary constant C_I7 = -7 / 2
dictionary constant C_I8 = 0x7fffffffffffffff + 1
dictionary constant C_I9 = 1e3 - 1000
dictionary constant C_S1 = ""
dictionary constant C_S2 = "\u007f\u0080\u009f\u2028\u2029\ud800 / \b\f\r\t"
dictionary constant C_S3 = """
"""
dictionary constant C_S4 = "tab	in string"
dictionary constant C_S5 = "\\u0041 \/ </ 	"
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  sync command X(a: F32, b: F64, s: string size 3, e: E) opcode 0xFFFFFFFF
  telemetry F: F64 low { red -1e308 * 10, orange -0.0, yellow 5e-324 } high { yellow 1e21, orange 1e22, red 1e308 * 10 }
  telemetry G: F32 low { red -1 } high { red 16777217 }
  telemetry H: U64 high { red 18446744073709551615 }
  telemetry I: I64 low { red -9223372036854775808 }
  param P1: F32 default 0.1
  param P2: F64 default 0.1
  param P3: F32 default 16777217
  param P4: U64 default 18446744073709551615
  param P5: I8 default -128
  param P6: F32 default 3.4028235e38
  param P7: F32 default 1e39
  param P8: F64 default 1e400
  param P9: F32 default 1.401298464324817e-45
  param P10: string default "é\u0000\n"
  param P11: S default { f = 1e-5, d = 123456789012345680000.0 }
  param P12: A default [0.1, -0.0, 1e39]
  param P13: bool default true
  param P14: E default E.C
}
struct S { f: F32, d: F64, a: [3] F32, s: string size 2 }
array A = [3] F32
instance c: C base id 0x100
deployment topology T { instance c }
