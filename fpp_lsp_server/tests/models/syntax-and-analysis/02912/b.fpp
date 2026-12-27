module R1 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: NoSuch base id 1
}
template Tm_3(type t_3) { array A_3 = [0] t_3 }
