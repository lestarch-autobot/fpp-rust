module R0 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: C base id 1
instance i: C base id 2
}
module R1 {
instance q: Q base id
}
