port P
passive component C { sync input port i: P
 output port o: P }
instance c: C base id 1
topology B { instance c
 port p = c.i }
topology A { instance B
 connections K { c.o -> B.p } }
topology Z { import A
 instance B }
