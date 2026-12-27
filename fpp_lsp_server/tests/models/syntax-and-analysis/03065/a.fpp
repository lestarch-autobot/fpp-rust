module R0 {
interface I { sync input port p: IP
 sync input port p: IP }
port IP
}
module R1 {
port P(ref a: U32) -> U32
}
module R2 {
array Q = [] U32
}
