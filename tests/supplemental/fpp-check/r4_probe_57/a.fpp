port P
passive component C { output port p: [2] P }
instance c: C base id 0x100
topology T { instance c
 connections X { c.p[4294967296] -> c.p[4294967297] } }
