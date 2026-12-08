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
topology A implements I { instance c
 port i = c.i
 port o = c.o }
module template T(instance x: I) { topology Top { instance x
 instance m
 connections K { m.o -> x.i
 x.o -> m.i
 m.o[1] -> x.i
 x.o -> m.i[0] } } }
module N { expand T(instance A) }
