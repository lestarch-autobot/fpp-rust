active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut

  sync command S1
  guarded command G1(a: U8)
  async command A1 priority 0xFFFFFFFF block
  async command A2 opcode 0x20 assert
  async command A3 drop
  async command A4 hook
  event E1 severity activity low format "x"
  event E2 severity activity high id 0x20 format "x" throttle 1
  event E3 severity command format "x" throttle 0xFFFFFFFF every {seconds=0xFFFFFFFF}
  event E4 severity diagnostic format "x" throttle 2 every {useconds=1}
  event E5 severity warning low format "x" throttle 2 every {seconds=0,useconds=0}
  event E6 severity warning high format "x"
  event E7 severity fatal format "x"
  telemetry T1: U32 update always
  telemetry T2: U32 update on change id 0x30
  telemetry T3: I32 low { yellow -1 } 
  telemetry T4: I32 high { red 5 } low { red -5, orange -4, yellow -3 }
  telemetry T5: U8 low { red 0 } high { red 255 }
  param P1: U32
  param P2: U32 default 1 id 0x40 set opcode 0x80 save opcode 0x81
  external param P3: U32
  param P4: bool default true
  param P5: string size 4 default "abcd"
  product record R1: U32
  product record R2: U32 array id 0x10
  product container C1
  product container C2 id 0x10 default priority 0
  product container C3 default priority 0xFFFFFFFF

}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
