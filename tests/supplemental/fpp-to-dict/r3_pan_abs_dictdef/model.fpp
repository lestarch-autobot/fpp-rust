type A
dictionary array Arr = [2] A
dictionary struct S { m: A }
dictionary type A1 = A
dictionary constant k = Arr
active component C {
  include "comp_ports.inc"
  
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
