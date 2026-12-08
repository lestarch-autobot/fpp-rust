port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { topology Top { instance x
 instance d
 connections K { x.o -> d.i
 d.o -> x.i } } }
port Q(a: U32)
passive component Z { sync input port i: Q
 output port o: Q }
instance z: Z base id 0x900
module O { expand T(instance z) }
