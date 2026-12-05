interface I {
  param set port prmSetOut
  product send port productSendOut
  event port eventOut
  param get port prmGetOut
  command recv port cmdIn
  command resp port cmdResponseOut
}
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  param set port prmSetOut
  command resp port cmdResponseOut
  product request port productRequestOut
  time get port timeGetOut
  import I
}
