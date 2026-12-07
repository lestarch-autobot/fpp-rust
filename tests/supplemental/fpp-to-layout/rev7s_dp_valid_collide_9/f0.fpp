# valid: containers and records with these names and explicit ids in reverse
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product send port productSendOut
  product record rxAaAaAaAa: U32 id 9
  product container dxAaAaAaAa id 9 default priority 0
  product record rxAaAaAaBB: U32 id 8
  product container dxAaAaAaBB id 8 default priority 1
  product record rxAaAaBBAa: U32 id 7
  product container dxAaAaBBAa id 7 default priority 2
  product record rxAaAaBBBB: U32 id 6
  product container dxAaAaBBBB id 6 default priority 3
  product record rxAaBBAaAa: U32 id 5
  product container dxAaBBAaAa id 5 default priority 4
  product record rxAaBBAaBB: U32 id 4
  product container dxAaBBAaBB id 4 default priority 5
  product record rxAaBBBBAa: U32 id 3
  product container dxAaBBBBAa id 3 default priority 6
  product record rxAaBBBBBB: U32 id 2
  product container dxAaBBBBBB id 2 default priority 7
  product record rxBBAaAaAa: U32 id 1
  product container dxBBAaAaAa id 1 default priority 8
}
instance c: C base id 0x100
topology T {
  instance c
}
