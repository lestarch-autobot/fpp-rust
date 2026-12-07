port P
active component C { internal port ip
 sync input port i: P
 output port o: P }
instance c: C base id 1 queue size 1
instance d: C base id 0x100 queue size 1
topology T { instance c
 port p = c.i }
topology U { instance T
 port p2 = T.p }
topology V { instance U
 instance d
 connections K { d.o -> U.p2 } }
