port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
interface J { sync input port j: P }
module template T(instance x: J) { topology Top { instance x } }
module M { expand T(instance c) }
