enum E { X, Y }
array A = [2] U8
type T
type Al = string size 5
type AlA = A
type AlS = S0
@ S0
struct S0 { @ x
 x: U8 @< xx
}
struct S1 { a: U8, b: I8, c: U16, d: I16, e: U32, f: I32, g: U64, h: I64, i: F32, j: F64, k: bool, l: string, m: string size 7, n: E, o: A, p: S0, q: T, r: Al, s: AlA, t: AlS }
struct S2 { a: [3] U8, b: [2] string size 4, c: [2] E, d: [2] A, e: [2] S0, f: [2] T, g: [2] bool, h: [2] F64, i: [2] Al, j: [1] U8 }
struct S3 { a: U8 format "{x}", b: F32 format "{.2f}", c: [2] F64 format "{e}", d: string format "<{}>", e: [2] string format "<{}>", f: E format "e={}", g: U8 format "100%% {{{}}}", h: I32 format "{o}", i: U8 format "{c}", j: F64 format "{.10g}" , k: bool format "b={}", l: A format "{}", m: S0 format "{}"}
struct S4 { a: U8, b: string, c: [2] U8, d: S0, e: E, f: F32, g: bool } default { a = 1, b = "x\"y", c = 3, d = { x = 9 }, e = E.Y, f = 1.5, g = true }
struct S5 { a: [2] U8, b: U64, c: I64 } default { a = 7, b = 18446744073709551615, c = -9223372036854775808 }
struct S6 { a: S4, b: [2] S4 }
struct S7 { a: [3] S2 } 
module M { struct SM { a: S1, e: E, m: M.N.EN } 
  module N { enum EN { A }
  struct SN { s: M.SM, t: S0 } } }
struct S8 { m: M.N.SN, n: [2] M.N.SN }
struct S9 { f32: F32, u8: [2] U8 }
struct S10 { x: U32
y: U32

z: U32,
}
