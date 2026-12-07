port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I, instance y: I) { topology Top { instance x
 instance y
 connections K { x.o -> y.i
 y.o -> x.i } } }
module O { expand T(instance c, instance c) }
module O2 { expand T(instance c, instance d) }
module O3 { expand T(instance d, instance nope) }
