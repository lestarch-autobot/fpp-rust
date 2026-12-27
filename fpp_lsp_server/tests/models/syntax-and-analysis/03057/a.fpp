module R0 {
topology Q { connections c { a.b -> } }
}
module R1 {
constant q = 0x
}
module R2 {
passive component C { sync input port p: serial
 match p with q }
}
module R3 {
constant c = -"x"
}
