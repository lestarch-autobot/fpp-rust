enum E { A }
array A = [2] U8
struct S { x: U8 }
type T
type AS = string size 3
type AAS = AS
type AU = U8
type AE = E
port P0
port P1 -> bool
port P2(a: U8) -> AS
port P3(a: string size 2 * 3 + sizeof(U8), ref b: string, c: AS, ref d: AAS) -> string size 9
port P4(ref a: U8, ref e: E, ref ar: A, ref s: S, ref t: T, ref au: AU, ref ae: AE)
port P5(a: T) -> T
port P6(class: U8, namespace: E, this_: A) -> AE
port P7(a: F32, b: F64, c: bool, d: I64, e: U64) -> F32
@ port annotation */ tricky
port P8(
  @ param a
  a: U8 @< post a \
  @ param b "quoted"
  b: U8
) -> AU @< post port
module M { port P(a: M.T2, b: E) -> M.T2
  type T2 = U16
  module N { port Q(a: T2) } }
port P9(a: S, b: A) -> S
port P10(a: A) -> A
