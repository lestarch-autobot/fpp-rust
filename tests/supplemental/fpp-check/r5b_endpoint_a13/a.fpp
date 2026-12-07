port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { topology Top { instance x
 instance d
 port i = x.i
 port o = x.o
 connections K { x.o -> d.i } } 
 topology Up { instance Top
 instance c
 connections K { Top.o -> c.i
 c.o -> Top.i } } }
topology E { }
module O { expand T(instance E) }
