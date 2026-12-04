@ Special ports without any use
active component OnlySpecial {
  async input port a: Fw.Cmd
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
  async product recv port productRecvIn priority 3 hook
  product send port productSendOut
}
queued component SyncProductRecv {
  sync product recv port productRecvIn
  product request port productRequestOut
  product send port productSendOut
  time get port timeGetOut
  async input port a: [0x2] Fw.Cmd hook
  product record R: U8 id 0
  product container C id 0 default priority 0xFFFFFFFF
}
passive component GuardedProductRecv {
  guarded product recv port productRecvIn
  product request port productRequestOut
  product send port productSendOut
  time get port timeGetOut
  product record R: string size 1 array id 0
  product record R2: string id 1
  product container C
}
