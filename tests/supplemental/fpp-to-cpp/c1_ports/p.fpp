enum E { X, Y }
array A = [2] U8
struct S { x: U8 }
type T
type Al = string size 5
type AlU = U32
type AlE = E
type AlT = T
@ P0
port P0
port P1(a: U8, b: I8, c: U16, d: I16, e: U32, f: I32, g: U64, h: I64, i: F32, j: F64, k: bool, l: string, m: string size 7, n: E, o: A, p: S, q: T, r: Al, s: AlU, t: AlE, u: AlT)
port P2(ref a: U8, ref l: string, ref m: string size 7, ref n: E, ref o: A, ref p: S, ref q: T, ref r: Al, ref k: bool, ref f: F64, ref s: AlU, ref t: AlE, ref u: AlT)
port R1 -> U32
port R2 -> E
port R3 -> A
port R4 -> S
port R5 -> T
port R6 -> string
port R7 -> string size 9
port R8 -> Al
port R9 -> AlU
port R10 -> bool
port R11 -> F64
port R12(a: U8, ref b: string) -> AlE
port R13 -> AlT
port PS(s1: string size 3, s2: string size 3, s3: string size 80, s4: string, ref s5: string size 3)
port PA(@ pre
 a: U8 @< post
 @ pre2
 b: U8)
module M { port PM(e: E, m: M.F, a: A) -> M.F
  enum F { A } 
  module N { port PN(p: M.F) } }
port BufferSend(fwBuffer: Fw.Buffer)
module Fw { type Buffer }
