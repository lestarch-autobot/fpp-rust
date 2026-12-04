@ An array of U8
array A1 = [3] U8
array A2 = [2] A1 default [[1,2,3],[4,5,6]]
array A3 = [2] A2
array AS = [2] string
array AS2 = [2] string size 40 default ["a\"b\\c", "\n\t"] format "s={}"
array AS3 = [1] string size 0x10
array AB = [2] bool default [true, false]
array AF = [2] F32 format "{.3f}"
array AF2 = [2] F64 format "{e} %% {{ }} \" \\"
array AF3 = [2] F64 format "{g}"
array AO = [2] U16 format "{o}"
array AC = [2] U8 format "{c}"
array AD = [2] I64 format "{d}"
array AX = [2] I64 format "{x}"
array AU64 = [2] U64 default 18446744073709551615
array AI64 = [2] I64 default -9223372036854775808
array AI32 = [2] I32 default -2147483648
array AI8 = [2] I8 default [-128, 127]
enum E { X, Y, Z }
array AE = [3] E default [E.Z, E.Y, E.X]
array AE2 = [3] E
struct S { x: U32, y: string, z: [3] F32 }
array ASt = [2] S
array ASt2 = [2] S default [{x=1,y="q",z=1.5}, {x=2,y="",z=2}]
type T
array AT = [2] T
type Al = U32
type Al2 = Al
type AlS = string size 12
type AlA = A1
array AAl = [2] Al2 format "{x}"
array AAlS = [2] AlS
array AAlA = [2] AlA
array Big = [256] U8
array One = [1] U8 @< post annotation
array Expr = [1 + 2 * 3] U8 default 0xFF
module M { module N { array A = [2] A1
  array B = [2] M.N.A
  enum F: U8 { P = 1, Q = 2 } default Q
  array C = [2] F } }
array FQ = [2] M.N.F
