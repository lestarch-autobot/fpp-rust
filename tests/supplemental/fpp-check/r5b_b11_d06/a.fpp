port P
active component C { internal port ip
 sync input port i: P
 output port o: P }
instance c: C base id 1 queue size 1
instance d: C base id 0x100 queue size 1
interface I { sync input port ip: P }
module template M(instance x: I) { topology T { instance x
 instance d
 connections K { d.o -> x.ip } } }
module N { expand M(instance c) }
