module R0 {
type T = NoSuch
}
module R1 {
constant q = 0x
}
module R2 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: C base id 1
instance j: C base id 1
}
