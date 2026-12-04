interface I {
  product request port c
  product send port d
  event port eventOut
  product get port a
  product recv port b
  param get port prmGetOut
  command recv port cmdIn
  command resp port cmdResponseOut
  command reg port cmdRegOut
  time get port timeGetOut
  text event port textEventOut
  telemetry port tlmOut
  param set port prmSetOut
}
topology A implements I {
}
