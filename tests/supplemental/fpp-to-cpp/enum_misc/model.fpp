@ Sparse values make several intervals
enum Sparse : I8 {
  A = -128 @< lowest
  B = -3
  C = -2
  D = 0
  E = 5
  F = 6
  G = 127
} default F
enum Single { ONLY }
enum Big : U64 { LO = 0, HI = 0xFFFFFFFFFFFFFFFF }
enum Small : U8 { X = 255, Y = 254 }
module M {
  module N {
    @ Pre annotation
    enum Nested : I64 { NEG = -9223372036854775808, POS = 9223372036854775807 } default POS
  }
}
