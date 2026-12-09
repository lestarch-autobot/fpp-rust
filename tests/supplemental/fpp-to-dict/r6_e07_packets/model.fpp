active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
telemetry X: U32
telemetry Y: U32
telemetry Z: U32
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c
  telemetry packets P1 { packet A id 0 group 0 { c.X } packet B group 0xFF { c.Y c.X } } omit { c.Z }
  telemetry packets P0 { packet Z id 0xFFFF group 3 { c.X c.Y c.Z c.X } packet A group 1 { } }
  telemetry packets Empty { } omit { c.X c.Y c.Z }
}
