module R0 {
passive component C { sync input port p: CP
 sync input port p: CP }
port CP
}
module R2 {
template Tm(constant c: U32) { constant d = c + nosuch }
}
