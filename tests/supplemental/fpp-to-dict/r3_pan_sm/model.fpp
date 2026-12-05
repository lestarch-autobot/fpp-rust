state machine SM { action a: S
 signal s: A
 initial enter X
 state X }
type A
struct S { m: A }
active component C {
  include "comp_ports.inc"
  state machine instance sm: SM
  product record r: U8
  product container k
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
