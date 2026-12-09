port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
topology A { instance c
 port a = c.o }
topology B { instance A
 port b = A.a
 port c2 = A.nope }
