interface I {
  product get port productGetOut
  command recv port cmdIn
  command resp port cmdResponseOut
  param get port prmGetOut
  command reg port cmdRegOut
  param set port prmSetOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  product send port productSendOut
  product request port productRequestOut
  time get port timeGetOut
}
passive component C {
  event port eventOut
  time get port timeGetOut
  param set port prmSetOut
  product request port productRequestOut
  telemetry port tlmOut
  param get port prmGetOut
  text event port textEventOut
  command resp port cmdResponseOut
  command reg port cmdRegOut
  command recv port cmdIn
  product get port productGetOut
  product send port productSendOut
  import I
}
