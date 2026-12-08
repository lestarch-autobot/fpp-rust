dictionary array AA = [3] string size 5 default ["\u00e9", "\\\"", "abcde"]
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
