port P
passive component C { output port o: [2] P
 sync input port i: [2] P
 match o with i }
instance c: C base id 1
instance d: C base id 100
topology S { instance d
 port pi = d.i
 port po = d.o }
topology T { instance c
 instance S
 connections K { c.o[0] -> S.pi[1]
 S.po[1] -> c.i[0] } }
