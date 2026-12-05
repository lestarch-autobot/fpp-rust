type A
type A1 = A
active component C {
  include "comp_ports.inc"
  event E(a: A1) severity fatal format "{}"
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
