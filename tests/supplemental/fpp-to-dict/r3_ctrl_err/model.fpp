@ ann 1a []
dictionary constant c1a = "ab" @< post []
active component C {
  include "comp_ports.inc"
  event E(a: U8) severity fatal format "[ ] {}"
  telemetry t: U8 format "{}"
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
