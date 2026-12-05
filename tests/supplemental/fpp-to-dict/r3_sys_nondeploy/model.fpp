active component C {
  include "comp_ports.inc"
  telemetry t: string
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1

topology T { instance c }
system S: T
