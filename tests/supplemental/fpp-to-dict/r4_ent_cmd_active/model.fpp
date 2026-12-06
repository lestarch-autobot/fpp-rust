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
  async command a priority 10 assert
  async command b(x: U8) opcode 0x10 priority -3 block
  async command c priority 2147483647 drop
 async command d priority 99999999999999999999 hook
 async command e priority 1 + 2
 sync command f
 guarded command g
}
instance c: C base id 0 queue size 1
 deployment topology T { instance c }
