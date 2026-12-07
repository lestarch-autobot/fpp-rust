port P
passive component C { output port o: [2] P
 sync input port i: [2] P
 match o with i }
passive component D { sync input port i: P
 output port o: P }
instance c: C base id 1
instance d: D base id 100
topology S { instance d
 port pi = d.i
 port po = d.o }
topology T { instance c
 instance S
 connections K { c.o -> S.pi
 S.po -> c.i } }
