type TU = U8
type TTU = TU
enum E1 : TTU { A = 255, B = 0 } default A
enum E2 : I8 { A = -128, B = 127, C = -1 }
enum E3 : U64 { A = 18446744073709551615, B = 0x8000000000000000 }
enum E4 : I64 { A = -9223372036854775808, B = 9223372036854775807 }
enum E5 { A = 1 << 4, B = (3 * 5 - 1) / 2, C = E1.A + 1, D = 2147483647 }
enum E6 : U16 { A = 1.9, B = 3.0 * 2, C = 65535.99 }
module M { enum E { A, B, C } default M.E.C
  constant c = E.A }
enum class_ { new_, delete_ }
enum E7 : I32 { A = -2147483648 }
enum E8 { A, B, C, D, E, F, G, H, I, J, K, L, M, N, O, P, Q, R, S, T, U, V, W, X, Y, Z }
@ pre
@ second line
enum E9 { @ a pre
A = 1 @< a post
@ b pre
B = 5 @< b post
} @< post enum
