enum E { A = 2 }
constant c = 3
active component D {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

 async command k priority 0x1FFFFFFFFFFFFFFFFFFFFFFFF
 async command k2 opcode 7 priority 0x1FFFFFFFFFFFFFFFFFFFFFFFF drop
}
instance d: D base id 0x900 queue size 0x1FFFFFFFFFFFFFFFFFFFFFFFF stack size 0x1FFFFFFFFFFFFFFFFFFFFFFFF priority 0x1FFFFFFFFFFFFFFFFFFFFFFFF
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut


}
instance c: C base id 0x100
deployment topology T {
 instance c
 instance d
}
