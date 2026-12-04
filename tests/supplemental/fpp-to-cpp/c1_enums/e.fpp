@ Enum
@ multi-line
enum E0 { A @< a
  B @< b
}
enum E1: U8 { A = 0, B = 255 }
enum E2: I8 { A = -128, B = 127 } default B
enum E3: U64 { A = 0, B = 18446744073709551615 }
enum E4: I64 { A = -9223372036854775808, B = 9223372036854775807 }
enum E5: U16 { A = 0x10, B = 1 + 2, C = 7 * 3 }
enum E6: I32 { A = -1 }
enum E7 { Aa, aA, A_ }
type T8 = U8
enum E8: T8 { A, B }
type T9 = T8
enum E9: T9 { A = 3 } default A
constant c = 5
enum E10 { A = c, B = c + 1 }
enum E11: U32 { A = 4294967295 }
module M { enum EM { A, B } default B
  module N { enum E2N { C } } }
enum Many { V0, V1, V2, V3, V4, V5, V6, V7, V8, V9, V10, V11, V12, V13, V14, V15, V16, V17, V18, V19, V20 }
