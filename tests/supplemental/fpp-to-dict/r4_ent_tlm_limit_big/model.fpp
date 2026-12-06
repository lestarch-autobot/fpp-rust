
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

  telemetry f: U64 low { red 18446744073709551616, yellow -1 } high { red 99999999999999999999999999 }
 telemetry g: F32 low { red 16777217 } high { red 0.1 }
 telemetry h: I8 high { red 1e3 }

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
