module R0 {
array A = [3] U32 default [1, 2]
}
module R1 {
enum E { A, A }
}
module R2 {
type Q = string size
}
module R3 {
struct S { a: F32 format "{x}" }
}
