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

 async command k priority 18446744073709551615
 async command k2 opcode 7 priority 18446744073709551615 drop
}
instance d: D base id 0x900 queue size 18446744073709551615 stack size 18446744073709551615 priority 18446744073709551615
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
