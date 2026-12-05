interface I {
  time get port timeGetOut
  command reg port cmdRegOut
  command recv port cmdIn
  param set port prmSetOut
  product send port productSendOut
  command resp port cmdResponseOut
  product request port productRequestOut
  telemetry port tlmOut
  product get port productGetOut
}
passive component C {
  product send port productSendOut
  param get port prmGetOut
  command reg port cmdRegOut
  event port eventOut
  product request port productRequestOut
  text event port textEventOut
  time get port timeGetOut
  command resp port cmdResponseOut
  product get port productGetOut
  import I
}
