port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
module template T(instance x: I) { topology Top { instance x
 instance d
 connections K { x.o -> d.i
 d.o -> x.i } } }
module O { expand T(instance E) }
topology E { instance c
 port i = c.i
 port o = c.o }
instance c: C base id 1
instance d: C base id 0x100
