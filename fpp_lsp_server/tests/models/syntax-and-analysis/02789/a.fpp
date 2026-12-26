module R0 {
port P(ref a: U32) -> U32
}
module R1 {
passive component C { sync input port p: CP
 output port o: CP2 }
port CP
port CP2(a: U32)
instance i: C base id 1
topology T { instance i
 connections c { i.o -> i.p } }
}
instance q_2: Q_2 base id
module R3 {
port P -> NoSuch
}
