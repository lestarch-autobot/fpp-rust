interface I {
  param set port prmSetOut
  telemetry port tlmOut
  command reg port cmdRegOut
  product send port d
  command resp port cmdResponseOut
  time get port timeGetOut
  event port eventOut
  param get port prmGetOut
  command recv port cmdIn
  product request port c
  product recv port b
  text event port textEventOut
  product get port a
}
topology A implements I {
}
