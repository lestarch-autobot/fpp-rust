module R0 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: NoSuch base id 1
}
module R1 {
array Q = [] U32
}
module R2 {
constant big = 0x100000000
}
