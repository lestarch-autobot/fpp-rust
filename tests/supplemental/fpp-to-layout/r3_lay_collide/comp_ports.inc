  async input port schedIn: Svc.Sched
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
