dictionary constant q1_x = -500
array T0_0 = [1] U8
module M {
active component C {
  include "comp_ports.inc"
  sync command K1(a: T0_0) opcode 3
  event E1(a: T0_0) severity activity high id 3 format "{}" throttle 1
  telemetry t1: T0_0 id 3
  param p1: U8 default 0 id 3 set opcode 6 save opcode 7
  product record r1: T0_0 id 3
  product container k1 id 3
}
instance c2: C base id 196608 queue size 10 stack size 1024 priority 1
instance c1: C base id 131072 queue size 10 stack size 1024 priority 1
instance c0: C base id 65536 queue size 10 stack size 1024 priority 1
}
deployment topology T {
  instance M.c1
  instance M.c0
  instance M.c2
  telemetry packets PS {
    packet P1 id 2 group 0 { M.c2.t1, M.c0.t1, M.c1.t1 }
  }
}
