interface I {
  command reg port cmdRegOut
  event port eventOut
  product get port productGetOut
  telemetry port tlmOut
  product send port productSendOut
  product request port productRequestOut
  time get port timeGetOut
  command resp port cmdResponseOut
  param get port prmGetOut
  command recv port cmdIn
  text event port textEventOut
  param set port prmSetOut
}
passive component C {
  command resp port cmdResponseOut
  product send port productSendOut
  product request port productRequestOut
  product get port productGetOut
  param set port prmSetOut
  event port eventOut
  command recv port cmdIn
  command reg port cmdRegOut
  time get port timeGetOut
  param get port prmGetOut
  telemetry port tlmOut
  text event port textEventOut
  import I
}
