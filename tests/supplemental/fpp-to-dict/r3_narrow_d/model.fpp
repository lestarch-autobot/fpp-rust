active component C {
  include "comp_ports.inc"
  async command A opcode 0xFFFFFFFF
  async command B opcode 0x1FFFFFFFF
  sync command D opcode 0xFFFFFFFFFFFFFFFF
  sync command E
  event Ev severity fatal id 0xFFFFFFFF format "x"
  event Ev2 severity fatal id 0x100000005 format "x"
  event Ev3 severity fatal format "x"
  telemetry t: U8 id 0xFFFFFFFF
  telemetry t2: U8 id 0x100000007
  telemetry t3: U8
  param p: U8 id 0xFFFFFFFF set opcode 0x200000001 save opcode 0x200000003
  param p2: U8 id 0x100000009
  param p3: U8
  product record r: U8 id 0xFFFFFFFF
  product record r2: U8 id 0x10000000B
  product record r3: U8
  product container k id 0xFFFFFFFF default priority 0x100000001
  product container k2 id 0x10000000D
  product container k3
}
instance c: C base id 0xFFFFFFFFFFFFFFFFFF00 queue size 10 stack size 1024 priority 1
deployment topology T { instance c
 telemetry packets PS { packet P id 0x10001 group 7 { c.t }
   packet Q group 1 { c.t2 } } omit { c.t3 }
}
