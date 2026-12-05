enum E { A = 3 }
constant FW_FIXED_LENGTH_STRING_SIZE = 0x1FFFFFFFFFFFFFFFFFFFFFFF
active component C {
  include "comp_ports.inc"
  telemetry t: string
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1

deployment topology T { instance c }
