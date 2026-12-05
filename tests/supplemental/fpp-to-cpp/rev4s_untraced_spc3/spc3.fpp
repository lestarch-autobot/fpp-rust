interface I {
  event port eventOut
  time get port timeGetOut
  command reg port cmdRegOut
  telemetry port tlmOut
  param set port prmSetOut
  text event port textEventOut
}
passive component C {
  command reg port cmdRegOut
  telemetry port tlmOut
  product get port productGetOut
  text event port textEventOut
  param set port prmSetOut
  product request port productRequestOut
  import I
}
