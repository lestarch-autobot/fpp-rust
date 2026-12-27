module R0 {
type Q = string size
}
module R2 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: C base id 1
topology T { instance i
 connections c { i.o[1] -> i.p } }
}
