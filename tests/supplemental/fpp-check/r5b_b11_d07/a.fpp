port P
active component C { internal port ip
 sync input port i: P
 output port o: P }
instance c: C base id 1 queue size 1
instance d: C base id 0x100 queue size 1
topology T { instance c
 port p = c.i
 port q = c.o }
topology U { instance T
 connections K { T.q -> T.p
 T.p -> T.q } }
