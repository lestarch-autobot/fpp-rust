module R0 {
constant é = 1
}
module R2 {
passive component C { sync input port p: CP
 output port o: CP2 }
port CP
port CP2(a: U32)
instance i: C base id 1
topology T { instance i
 connections c { i.o -> i.p } }
}
