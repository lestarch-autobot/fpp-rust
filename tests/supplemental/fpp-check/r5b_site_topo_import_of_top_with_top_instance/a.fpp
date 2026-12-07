port P
passive component C { sync input port i: P
 output port o: P }
instance c: C base id 1
instance d: C base id 0x100
topology B { instance d
 port p = d.i }
topology A { instance B
 instance c
 connections K { c.o -> B.p } }
topology Z { import A }
