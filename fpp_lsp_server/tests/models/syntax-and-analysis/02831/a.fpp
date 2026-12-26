module R0 {
locate constant q at
}
module R2 {
passive component C { sync input port p: CP }
port CP
instance i: C base id 0x100 queue size 10
}
