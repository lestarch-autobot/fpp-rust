enum E { A }
 struct S { x: U8 }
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
  product record a: U8
 product record b: S array id 0x10
 product record c: string size 3 array
 product record d: E
 product container k
 product container l id 0x20 default priority 10
 product container m default priority 4294967295
 @ ann
 product container n default priority 0

}
instance c: C base id 0x100 queue size 1
 deployment topology T { instance c }
