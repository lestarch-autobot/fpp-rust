port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { instance x: C base id 0x700
 topology Top { instance x } }
module O { expand T(instance c) }
