module R0 {
@ annotation only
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
module R2 {
constant q = 1 +
}
module R3 {
enum E { A = 1, B = 1 }
}
