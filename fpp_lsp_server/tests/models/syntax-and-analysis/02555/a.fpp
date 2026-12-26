type T_0 = T_0
module R1 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: C base id 1
topology T { instance i
 connections c { i.o[1] -> i.p } }
}
module R2 {
state machine Q { initial enter }
}
