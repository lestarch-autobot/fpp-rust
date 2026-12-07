# every instance has the same base identifier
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
  telemetry T: U32
  event E severity activity high format "e"
  sync command K
}
instance xAaAaAaAa: C base id 0x100
instance xAaAaAaBB: C base id 0x100
instance xAaAaBBAa: C base id 0x100
instance xAaAaBBBB: C base id 0x100
instance xAaBBAaAa: C base id 0x100
instance xAaBBAaBB: C base id 0x100
instance xAaBBBBAa: C base id 0x100
instance xAaBBBBBB: C base id 0x100
instance xBBAaAaAa: C base id 0x100
topology T {
  instance xAaAaAaAa
  instance xAaAaAaBB
  instance xAaAaBBAa
  instance xAaAaBBBB
  instance xAaBBAaAa
  instance xAaBBAaBB
  instance xAaBBBBAa
  instance xAaBBBBBB
  instance xBBAaAaAa
}
