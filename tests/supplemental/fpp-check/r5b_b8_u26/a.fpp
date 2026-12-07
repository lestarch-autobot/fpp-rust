port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
active component Z { internal port ip
 sync input port i: P }
instance z: Z base id 0x900 queue size 10
topology A { instance z
 port a = z.ip
 connections K { z.ip -> z.i } }
