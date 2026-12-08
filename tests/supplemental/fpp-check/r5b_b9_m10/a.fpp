port P
passive component M2 { output port o: [2] P
 sync input port i: [2] P
 match o with i }
instance m: M2 base id 0x500
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
module template T(instance x: I) { topology Top { instance x
 port i = x.i
 port o = x.o } }
module N { expand T(instance c) }
topology Z { instance N.Top
 instance m
 connections K { m.o -> N.Top.i
 N.Top.o -> m.i } }
