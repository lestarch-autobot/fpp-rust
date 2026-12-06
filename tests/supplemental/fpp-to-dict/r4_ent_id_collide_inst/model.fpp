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
  telemetry a: U8
 telemetry b: U8
}
instance c: C base id 0
 instance d: C base id 1
 deployment topology T { instance c
 instance d }
