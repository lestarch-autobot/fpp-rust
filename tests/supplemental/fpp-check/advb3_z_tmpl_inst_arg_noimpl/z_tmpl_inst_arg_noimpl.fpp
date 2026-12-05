port P
interface I { output port o: P }
passive component C { }
instance c: C base id 0
module template T(instance i: I) { topology X { instance i } }
expand T(instance c)
