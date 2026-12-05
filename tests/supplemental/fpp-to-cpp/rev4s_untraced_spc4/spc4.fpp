interface I {
  event port eventOut
  time get port timeGetOut
  command reg port cmdRegOut
  product send port productSendOut
  product request port productRequestOut
  command recv port cmdIn
  param set port prmSetOut
  command resp port cmdResponseOut
  text event port textEventOut
  telemetry port tlmOut
  param get port prmGetOut
  product get port productGetOut
}
passive component C {
  event port eventOut
  command reg port cmdRegOut
  command resp port cmdResponseOut
  command recv port cmdIn
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  text event port textEventOut
  product send port productSendOut
  product request port productRequestOut
  time get port timeGetOut
  product get port productGetOut
  import I
}
