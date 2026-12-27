module R0 {
constant a = b
constant b = a
}
module R3 {
struct S { a: U32 } default { b = 1 }
}
