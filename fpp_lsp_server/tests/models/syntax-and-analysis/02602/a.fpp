module R0 {
array Q = [] U32
}
module R1 {
interface I { sync input port p: IP
 sync input port p: IP }
port IP
}
module R2 {
locate constant q at
}
module R3 {
constant a = b
constant b = a
}
