module R0 {
enum E { A, B } default C
}
module R1 {
type Q = string size
}
module R2 {
passive component C { sync input port p: CP }
port CP
instance i: C base id -1
}
module R3 {
array A = [2] A
}
