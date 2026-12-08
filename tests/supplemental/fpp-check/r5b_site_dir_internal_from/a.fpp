port P
active component C { internal port i
 sync input port p: P }
instance c: C base id 1 queue size 1 stack size 1 priority 1
topology T { instance c
 connections K { c.i -> c.p } }
