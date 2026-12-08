port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
interface J { import I
 import I }
interface K { import K }
interface L { import M }
interface M { import L }
