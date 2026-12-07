port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
topology E { }
topology F { instance E
 instance d
 connections K { E.o -> d.i } }
