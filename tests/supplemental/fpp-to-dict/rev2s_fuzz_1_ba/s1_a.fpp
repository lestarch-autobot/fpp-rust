dictionary struct BB0 { x: F32, y: string size 7 }

port P(a: U32)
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
  telemetry T0: BB0
  param R2: N2
}
