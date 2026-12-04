dictionary constant TIE1 = 723971460510092.25
dictionary constant TIE2 = 562949953421312.75
dictionary constant TIE3 = -1125899906842623.75
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  telemetry T: F64 high { red 723971460510092.25 }
  param P: F64 default 723971460510092.25
}
instance c: C base id 0x100
deployment topology T { instance c }
