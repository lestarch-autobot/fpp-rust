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
topology B { instance A }
topology D { import B
 instance c
 connections K { c.o -> A.i
 A.o -> c.i
 c.o -> m.i
 m.o -> c.i } }
