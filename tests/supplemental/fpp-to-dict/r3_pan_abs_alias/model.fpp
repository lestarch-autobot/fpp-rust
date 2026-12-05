type A
type A1 = A
type A2 = A1
active component C {
  include "comp_ports.inc"
  telemetry t: A2
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
