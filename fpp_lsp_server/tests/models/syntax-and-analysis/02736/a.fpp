module R0 {
constant q = 0x
}
module R1 {
passive component C { sync input port p: CP }
port CP
instance i: C base id 0x100 queue size 10
}
