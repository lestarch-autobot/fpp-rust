module R0 {
struct S { a: U32 } default { b = 1 }
}
module R1 {
instance q: Q base id
}
module R2 {
interface I { sync input port p: NoSuch }
}
