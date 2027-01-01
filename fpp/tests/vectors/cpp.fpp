type FwSizeStoreType = U16
constant FW_FIXED_LENGTH_STRING_SIZE = 256
enum E { X, Y }
struct S { a: U32, b: F32 }
type T
vector A = <3> U8
vector B = <3: U16> U8
vector D = <3> F32 format "{.03f}"
vector St = <3: U32> string size 80
vector VS = <2> S
vector VV = <2: U8> A
vector VE = <5> E
vector VT = <5> T
struct Q { v: VV, w: [3] B, x: A }
array F = [2] A
module M {
  @ doc
  vector Vb = <4> bool  @< post
}
