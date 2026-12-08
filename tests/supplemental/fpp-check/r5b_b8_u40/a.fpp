port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { topology Top { instance x
 connections Pat { health connections instance x
 event connections instance x } } }
module O { expand T(instance c) }
