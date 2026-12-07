dictionary type T3 = string size 0x7FFFFFFF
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
  telemetry T: T3
  
}
instance c: C base id 0x100
deployment topology T { instance c }
