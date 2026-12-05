type A
array Arr = [2] A
struct S { m: [2] A }
active component C {
  include "comp_ports.inc"
  sync command K(a: Arr, b: S)
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
