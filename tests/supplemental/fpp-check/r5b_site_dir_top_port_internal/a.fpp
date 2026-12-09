active component C { internal port i }
instance c: C base id 1 queue size 1 stack size 1 priority 1
topology T { instance c
 port q = c.i }
