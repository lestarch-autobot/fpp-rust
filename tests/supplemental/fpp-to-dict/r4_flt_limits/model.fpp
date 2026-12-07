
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

  telemetry t1: F32 low { red -1e999, orange 0.1, yellow 1 } high { yellow 1e39, red 1e999 }
  telemetry t2: U8 low { red 1.5 } high { red 2.5e0 }
  telemetry t3: F64 high { red 1, orange 0.1, yellow -0.0 } low { yellow 3 }
  telemetry t4: I64 high {red 9223372036854775807} low {red -9223372036854775808}

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
