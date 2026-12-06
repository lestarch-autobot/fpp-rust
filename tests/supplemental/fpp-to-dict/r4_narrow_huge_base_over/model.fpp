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
  sync command a opcode 1
 telemetry t: U8

}
instance c: C base id 0xFFFFFFFFFFFFFFFF
deployment topology T { instance c }
