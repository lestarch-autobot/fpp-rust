module R0 {
state machine Q { initial enter }
}
module R1 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: C base id 1
topology T { instance i
 instance i }
}
