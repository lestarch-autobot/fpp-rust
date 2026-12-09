port P
interface I { sync input port i: P
 output port o: P }
passive component C { import I }
instance c: C base id 1
instance d: C base id 0x100
passive component Z { command recv port cmdIn
 command reg port cmdRegOut
 command resp port cmdResponseOut
 sync command X }
instance z: Z base id 0x900
topology A { instance z
 port a = z.cmdIn
 port b = z.cmdRegOut
 command connections instance z }
topology B { instance A
 connections K { A.b -> A.a } }
