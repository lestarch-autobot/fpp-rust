port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
topology A implements I { instance c
 port o = c.o
 port i = c.i }
topology B { instance A
 instance c
 connections K { A.o -> c.i
 c.o -> A.i
 c.o -> c.i } }
