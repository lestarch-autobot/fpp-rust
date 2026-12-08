port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
passive component Z { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 sync command X
 import I }
instance z: Z base id 0x900
module template T(instance x: I) { topology Top { instance x
 instance z
 command connections instance x
 command connections instance x { z } } }
module O { expand T(instance z) }
module O2 { expand T(instance c) }
