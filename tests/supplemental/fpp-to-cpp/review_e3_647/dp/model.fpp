module Fw { port DpRequest; port DpResponse; port DpSend; port DpGet -> U32; port Time }
active component D {
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  time get port timeGetOut
  product record R1: U32 id 1
  product record R2: F64 array id 2
  product container C1 id 0 default priority 10
}
