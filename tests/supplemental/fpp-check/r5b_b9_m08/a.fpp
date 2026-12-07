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
 instance c
 port i = m.i
 port o = m.o
 connections K { m.o[0] -> c.i
 c.o -> m.i[1] } }
topology B { instance A
 instance d
 connections K { d.o -> A.i
 A.o -> d.i } }
