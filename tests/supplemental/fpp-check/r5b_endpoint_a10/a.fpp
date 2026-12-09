port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(interface X) { passive component D { import X } 
 instance dd: D base id 0x200 }
module O { expand T(interface C) }
