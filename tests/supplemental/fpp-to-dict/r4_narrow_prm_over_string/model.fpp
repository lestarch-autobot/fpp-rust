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
  param p: U8 id 0x7fffffff

}
instance c: C base id 0x7fffff00
deployment topology T { instance c }
