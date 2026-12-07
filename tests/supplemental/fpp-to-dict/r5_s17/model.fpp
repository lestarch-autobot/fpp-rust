constant FW_FIXED_LENGTH_STRING_SIZE2 = 1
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
  telemetry T: string
  
}
instance c: C base id 0x100
deployment topology T { instance c }
