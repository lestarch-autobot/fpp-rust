struct S_0 { a_0: U32 } default { b_0 = 1 }
module R1 {
type Q = string size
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
