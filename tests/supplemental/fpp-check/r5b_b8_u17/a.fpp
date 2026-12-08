port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { topology Top implements I { instance x
 port o = x.o
 port i = x.i } }
module O { expand T(instance c) }
module O2 { expand T(instance O.Top) }
module O3 { expand T(instance O2.Top) }
topology Z { instance O3.Top
 instance d
 connections K { O3.Top.o -> d.i
 d.o -> O3.Top.i } }
