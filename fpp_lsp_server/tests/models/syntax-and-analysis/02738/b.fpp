module R1 {
struct S { a: U32 } default { b = 1 }
}
module R3 {
port P(a: NoSuch)
}
