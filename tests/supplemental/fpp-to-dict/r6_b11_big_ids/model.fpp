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
async command K opcode 0xFFFFFFFF
 event E severity activity high id 0xFFFFFFFF format "x"
}
instance c: C base id 0 queue size 10 stack size 1024 priority 1
deployment topology T { instance c }
