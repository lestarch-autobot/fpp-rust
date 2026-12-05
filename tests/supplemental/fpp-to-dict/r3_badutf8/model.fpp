@ bad ÿþ ann Ã
dictionary constant a = "xí €yÀ¯"
active component C {
  include "comp_ports.inc"
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology A { instance c }
deployment topology T { instance c }
deployment topology Z { instance c }
