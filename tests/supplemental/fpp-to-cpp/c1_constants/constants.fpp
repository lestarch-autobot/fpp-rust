@ float edge values
constant f0 = 0.0
constant f1 = 1e10
constant f2 = 1.0e-5
constant f3 = 0.1
constant f4 = 1e100
constant f5 = 1.7976931348623157e308
constant f6 = 4.9e-324
constant f7 = 3.4028235e38
constant f8 = 123456789.123
constant f9 = 1e7
constant f10 = 1e-3
constant f11 = 9999999.0
constant f12 = 0.001
constant f13 = -0.0
constant f14 = 1.0 / 3.0
constant f15 = 1e-4
constant f16 = 12345678.9
constant f17 = 1.0e23
constant f18 = 2.0e-323
constant f19 = 9007199254740993.0
constant f20 = 5e-324
constant f21 = 1e22
constant f22 = 1e21
constant f23 = .5
constant f24 = 5.
constant f25 = 1E+3
constant f26 = 0.30000000000000004
constant f27 = 100.0 * 1.1
constant f28 = 1 / 3
constant f29 = 1.0 / 0.3
constant f30 = -f5
constant f31 = 1e400
constant f32 = 2.2250738585072014E-308
@ integers
constant i0 = 0
constant i1 = 18446744073709551615
constant i2 = -9223372036854775808
constant i3 = 0xFFFFFFFFFFFFFFFF
constant i6 = 0x7fffffff
constant i7 = -(-(-1))
constant i8 = 7 / 2
constant i9 = -7 / 2
constant i10 = 2 * 3 + 4 - 5
constant i11 = 0XaB
constant i12 = 007
constant i13 = i1 + 1
@ bools
constant b0 = true
constant b1 = false
@ strings
constant s0 = ""
constant s1 = "a\"b"
constant s2 = "back\\slash"
constant s3 = "100% %d %s {}"
constant s4 = "tab	here"
constant s5 = "héllo wörld ☃ 😀"
constant s6 = """
  multi
    line "quoted" \q
  end
"""
constant s7 = "\n\t\\n"
constant s8 = "// not a comment /* */"
constant s9 = "?? trigraph ??/ ??="
constant s10 = "'single'"
constant s11 = """one line"""
constant s12 = """
"""
constant s13 = "\a\b\c"
enum E { A = 3, B = 0x10, C = 17 }
enum Neg : I8 { A = -128, B = 127 }
enum Big : U64 { A = 18446744073709551615 }
constant e0 = E.A
constant e1 = E.C
constant e2 = Neg.A
constant e3 = Big.A
@ not written: arrays, structs
constant a0 = [1, 2, 3]
constant st0 = { x = 1, y = "s" }
constant a1 = [[1.0, 2], [3, 4]]
module M {
  @ multi
  @ line annotation
  constant c = 1 @< post annotation
  module N { constant d = M.c + 1; constant s = "x" }
  module Empty { }
  module OnlyArr { constant a = [1] }
}
module M { constant again = 2.5 }
constant expr1 = M.N.d * 2
constant expr2 = (1 + 2) * 3.0
constant expr3 = s1
constant expr4 = b0
constant expr5 = f5
constant expr6 = a0[1]
constant expr7 = st0.x
constant expr8 = a1[1][0]
constant expr9 = st0.y
