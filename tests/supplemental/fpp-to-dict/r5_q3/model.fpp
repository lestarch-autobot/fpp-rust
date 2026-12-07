type AT
array AA = [2] AT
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
  telemetry T: AA
  
}
instance c: C base id 0x100
deployment topology T { instance c }
