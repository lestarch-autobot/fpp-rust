constant FW_FIXED_LENGTH_STRING_SIZE = 40
type FwSizeStoreType = U16
type Abs
type T = F32
enum E { A, B }
array Arr = [2] U8
struct Inner { a: U8, b: string size 4 } default { b = "xy" }
@ Pre annotation
struct S {
  @ A member array
  ma: [3] U32 format "{x}"
  @< with a post annotation
  ms: [2] string size 6
  mi: [2] Inner
  me: [2] E
  f32: F32 format "{.2f}"
  f64: F64 format "{g} units"
  b: bool
  u64: U64 format "{o}"
  i8: I8 format "{c}"
  abs: Abs
  t: T
  e: E
  arr: Arr
  inner: Inner
  str: string
} default { ma = 7, f32 = 1.5, e = E.B, str = "hello\n" } @< Post annotation
module M {
  struct Empty { x: [1] bool }
  struct OnlyStrings { s1: string size 1, s2: string size 300 }
  struct Nested { s: S, e: Empty } 
}
