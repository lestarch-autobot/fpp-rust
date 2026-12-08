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
async command K
}
instance c: C base id 0x100 queue size 10 stack size 1024 priority 1
instance c2: C base id 0x200 queue size 10 stack size 1024 priority 1
module M { deployment topology T { instance c } 
 module N { deployment topology T { instance c2 } } }
deployment topology T { instance c instance c2 }
topology NotDeployment { instance c }
deployment topology Empty { }
