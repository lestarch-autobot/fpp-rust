port P
passive component M2 { output port o: [2] P
 sync input port i: [2] P
 match o with i }
instance m: M2 base id 0x500
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
topology A { instance m
 port i = m.i
 port o = m.o }
topology B { instance A
 instance c
 connections K { c.o -> A.i[1]
 A.o[0] -> c.i
 unmatched A.o[1] -> c.i
 unmatched c.o -> A.i[0] } }
