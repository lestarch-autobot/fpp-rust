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
param P: F64 default 1e999
 param Q: F32 default -1e999
 telemetry W: F64 low { red -1e999 } high { red 1e999 }
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
