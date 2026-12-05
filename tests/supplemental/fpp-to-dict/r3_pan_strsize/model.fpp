enum E { A = 5 }
constant K = 1.0
type T = string size K
type T2 = string size true
dictionary type T3 = string size 0x7FFFFFFFFFFFFFFFFFFFF
dictionary type T4 = string size "x"
active component C {
  include "comp_ports.inc"
  telemetry t: string size E.A
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
