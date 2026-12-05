dictionary constant a = [1, 2]
dictionary constant b = { x = 1, y = [ "s", "t" ], z = { w = 1.5 } }
dictionary constant c = [ { x = 1 }, { x = 2 } ]
dictionary constant d = [ [ 1 ], [ 2 ] ]
active component C {
  include "comp_ports.inc"
  
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
