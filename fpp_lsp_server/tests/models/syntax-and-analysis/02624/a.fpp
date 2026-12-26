module R0 {
passive component C { sync input port p: CP }
port CP
instance i: C base id 0x100 queue size 10
}
module R1 {
constant é = 1
}
module R2 {
passive component C { async input port p: CP }
port CP
}
module R3 {
constant c = [1, "a"]
}
