port P
passive component C { sync input port i: P
 output port o: P }
instance c: C base id 1
topology A { instance B
 instance c
 connections K { c.o -> B.p } }
topology B { instance d
 port p = d.i }
instance d: C base id 0x100
