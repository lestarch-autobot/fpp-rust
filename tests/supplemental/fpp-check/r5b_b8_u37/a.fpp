port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
passive component M2 { output port o: [2] P
 sync input port i: [2] P
 match o with i }
instance m: M2 base id 0x500
topology A { instance m
 port o = m.o
 port i = m.i }
topology B { instance A
 instance c
 instance d
 connections K { A.o[1] -> c.i
 c.o -> A.i[0]
 A.o -> d.i
 d.o -> A.i
 d.o -> A.i } }
