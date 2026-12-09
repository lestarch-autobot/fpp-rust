port P
passive component C { sync input port i: [2] P
 output port o: [2] P
 match o with i }
instance c: C base id 1
instance d: C base id 0x100
topology E { instance d
 port i = d.i
 port o = d.o }
topology A { instance E
 instance c
 connections K { c.o -> E.i
 E.o -> c.i } }
