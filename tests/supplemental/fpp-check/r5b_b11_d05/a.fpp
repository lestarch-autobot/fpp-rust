port P
active component C { internal port ip
 sync input port i: P
 output port o: P }
instance c: C base id 1 queue size 1
instance d: C base id 0x100 queue size 1
topology T { instance c
 instance d
 connections K { c.ip -> d.ip
 unmatched c.ip[0] -> d.ip[0] } }
