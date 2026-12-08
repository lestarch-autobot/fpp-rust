@ ann "quote" \back	tab é 日本 😀 
@ second line
dictionary constant K_STR = "a\"b\\c é 日本 😀 \u0041 / </script>" @< post ann
dictionary constant K_NEG0 = -0.0
dictionary constant K_SUB = 4.9e-324
dictionary constant K_MIN = 2.2250738585072014e-308
dictionary constant K_BIG = 1.7976931348623157e308
dictionary constant K_E21 = 1e21
dictionary constant K_E7 = 1e7
dictionary constant K_E7m = 9999999.0
dictionary constant K_Em3 = 0.001
dictionary constant K_Em4 = 0.0001
dictionary constant K_F1 = 0.1 + 0.2
dictionary constant K_F2 = 1.0 / 3
dictionary constant K_F3 = 123456789012345680000.0
dictionary constant K_F4 = 100.0
dictionary constant K_F5 = 1.0e-5 * 3
dictionary constant K_I1 = 18446744073709551615
dictionary constant K_I2 = -9223372036854775808
dictionary constant K_I3 = 340282366920938463463374607431768211456
dictionary constant K_I4 = -340282366920938463463374607431768211456123456789
dictionary constant K_I5 = 0xFFFFFFFFFFFFFFFFFFFFFFFF
dictionary constant K_I6 = 1 - 2 * 3 + 7 / 2
dictionary constant K_B = true
dictionary constant K_E = E.B
dictionary constant K_STR_ML = """
  multi "line"
    indented \ back
  """
dictionary constant K_EMPTY = ""
dictionary constant K_CTRL = "\\u0001 \\n \\t"
enum E: I8 { A = -128, B = 0, C = 127 } default C
enum E2 { X, Y, Z }
enum E64: U64 { BIG = 18446744073709551615, ZERO = 0 }
@ struct ann
struct S {
  @ member ann
  a: U8 format "{x}" @< post member
  b: [3] F32 format "{.3f}"
  c: string size 5
  d: E
  e: [2] A1
  f: bool
  g: F64
  h: I64
  i: U64
  j: string
  k: T1
  l: S2
} default { a = 255, b = 1.5, c = "héllo", h = -9223372036854775808, i = 18446744073709551615, g = 1e300 }
struct S2 { x: [2] string size 3, y: A2 }
array A1 = [2] U16 default [65535, 0] format "{o}"
array A2 = [3] S3
struct S3 { p: F32, q: [2] E2 }
array A3 = [2] A1
array A4 = [4] string size 0x10 default ["a","b","c","d"]
array A5 = [1] T2
array A6 = [3] F32 default 0.1
array A7 = [2] F64 default [1e-7, 123456.789e3]
type T1 = U32
type T2 = T1
type T3 = S
type T4 = string size 12
type T5 = F32
type T6 = A3
type T7 = E
module M { module N { 
  enum E { A, B }
  struct S { e: E, f: M.N.E }
  array A = [2] S
  type T = A
  dictionary constant K = E.B
  dictionary type TU = F64
  dictionary array AU = [2] T
  dictionary struct SU { x: TU }
  dictionary enum EU: U16 { P = 7, Q = 9 } default Q
} }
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
  @ cmd ann
  async command C1(a: U8, @ arg ann
     b: string size 3, c: S, d: A1, e: E, f: F64, g: bool, h: T6) opcode 0x10 priority 10 assert
  sync command C2 opcode 0xFFFF
  guarded command C3(a: U8)
  async command C4 priority -5 drop
  async command C5 block
  async command C6 hook
  @ evt
  event E1(a: U8, b: string, c: S, d: F32) severity activity high id 0x20 format "a {} b {} c {} d {.2f} {{}}" throttle 5
  event E2 severity activity low format "x"
  event E3 severity command format "é 日本 \"q\" \\ {{"
  event E4(a: I32, b: U8, c: F32, d: F64, e: F32, f: U16, g: I8) severity diagnostic format "{x} {c} {f} {e} {g} {d} {o}"
  event E5 severity fatal format "f"
  event E6 severity warning high format "wh" throttle 1 every {seconds=10,useconds=500000}
  event E7 severity warning low format "wl" throttle 255 every {seconds=1}
  event E8(a: U64, b: I64) severity warning low id 0xFFFF format "{}{}" 
  @ tlm
  telemetry T1: U8 id 0x30 update always format "{x}" low { red -1, orange 0, yellow 1 } high { yellow 2, orange 3.5, red 255 }
  telemetry T2: S update on change
  telemetry T3: string size 40
  telemetry T4: F64 low { red -1.5e300 } high { red 1e-320 }
  telemetry T5: A2
  telemetry T6: T3
  telemetry T7: M.N.T
  telemetry T8: I64 low { red -9223372036854775808 } high { red 9223372036854775807 }
  telemetry T9: U64 high { red 18446744073709551615 }
  telemetry T10: F32 format "{.5e}" high { orange 0.1 }
  @ prm
  param P1: U8 default 3 id 0x40 set opcode 0x50 save opcode 0x51
  param P2: S
  param P3: string default "dé\n\"f"
  param P4: A3 default [[1,2],[3,4]]
  param P5: F64 default -0.0
  param P6: E default E.A
  param P7: S2 default { x = "ab", y = [{ p = 1.5, q = E2.Z },{ p = 1.5, q = E2.Z },{ p = 2.5, q = E2.X }] }
  external param P8: F32 default 1.0e10
  param P9: bool default true
  param P10: A6
  @ rec
  product record R1: U8 id 0x60
  product record R2: S array
  product record R3: A1 array id 0x70
  product record R4: string
  @ con
  product container Co1 id 0x80 default priority 3
  product container Co2
  product container Co3 default priority 0xFFFFFFFF
}
passive component D {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  telemetry X: M.N.TU
  telemetry Y: M.N.EU
  sync command Z
  event Ev severity activity low format "e"
}
instance c1: C base id 0x1000 queue size 10 stack size 1024 priority 1
instance c2: C base id 0xFFFF0000 queue size 10
module Q { instance d: D base id 0 }
instance d2: D base id 0x7FFFFFFF
deployment topology Top {
  instance c1
  instance c2
  instance Q.d
  instance d2
  telemetry packets P1 {
    packet A id 5 group 2 { c1.T1
      c1.T2
      Q.d.X }
    packet B group 0 { c2.T1 }
    packet C id 0xFFFF group 255 { d2.Y
     c1.T1 }
  } omit { c1.T3
    c1.T4
    c1.T5
    c1.T6
    c1.T7
    c1.T8, c1.T9, c1.T10, c2.T2, c2.T3,c2.T4,c2.T5,c2.T6,c2.T7,c2.T8,c2.T9,c2.T10,Q.d.Y,d2.X }
  telemetry packets Zeta { packet Only id 0 group 1 { c1.T1 } } omit { c1.T2,c1.T3, c1.T4, c1.T5, c1.T6, c1.T7, c1.T8, c1.T9, c1.T10, c2.T1, c2.T2, c2.T3,c2.T4,c2.T5,c2.T6,c2.T7,c2.T8,c2.T9,c2.T10,Q.d.X,Q.d.Y,d2.X,d2.Y }
  telemetry packets aaa { } omit { c1.T1, c1.T2,c1.T3, c1.T4, c1.T5, c1.T6, c1.T7, c1.T8, c1.T9, c1.T10, c2.T1, c2.T2, c2.T3,c2.T4,c2.T5,c2.T6,c2.T7,c2.T8,c2.T9,c2.T10,Q.d.X,Q.d.Y,d2.X,d2.Y }
}
module M { deployment topology Top2 { instance c1
  import NotDep } 
  topology NotDep { instance c2 }
}
deployment topology Empty { }
