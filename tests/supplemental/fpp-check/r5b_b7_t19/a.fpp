port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { topology Top { instance x
 connections K { x.nope -> x.i } } }
module M { expand T(instance c) }
