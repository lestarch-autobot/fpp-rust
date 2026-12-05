port P
interface I { output port o: P }
passive component C { output port o: P
 output port o2: P
 sync input port i: [2] P }
instance c: C base id 0
module template T(instance i: I) { topology X { instance i
 instance c
 connections Q { i.o -> c.i
 i.o2 -> c.i } } }
expand T(instance c)
