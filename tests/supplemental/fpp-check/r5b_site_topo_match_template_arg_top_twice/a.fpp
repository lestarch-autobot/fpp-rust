port P
interface I { sync input port i: [2] P
 output port o: [2] P }
passive component C { import I
 match o with i }
instance c: C base id 1
instance d: C base id 0x100
topology E { instance d
 port i = d.i
 port o = d.o }
module template T(instance x: I) { topology Top { instance x
 instance c
 connections K { x.o -> c.i
 c.o -> x.i
 x.o -> c.i
 c.o -> x.i } } }
module O { expand T(instance E) }
