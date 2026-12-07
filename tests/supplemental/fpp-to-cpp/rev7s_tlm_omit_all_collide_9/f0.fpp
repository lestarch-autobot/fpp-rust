# valid: one channel per instance, half in a packet, half omitted, in reverse order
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
}
instance xAaAaAaAa: C base id 256
instance xAaAaAaBB: C base id 512
instance xAaAaBBAa: C base id 768
instance xAaAaBBBB: C base id 1024
instance xAaBBAaAa: C base id 1280
instance xAaBBAaBB: C base id 1536
instance xAaBBBBAa: C base id 1792
instance xAaBBBBBB: C base id 2048
instance xBBAaAaAa: C base id 2304
deployment topology T {
  instance xAaAaAaAa
  instance xAaAaAaBB
  instance xAaAaBBAa
  instance xAaAaBBBB
  instance xAaBBAaAa
  instance xAaBBAaBB
  instance xAaBBBBAa
  instance xAaBBBBBB
  instance xBBAaAaAa
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      xAaAaBBBB.T
      xAaAaBBAa.T
      xAaAaAaBB.T
      xAaAaAaAa.T
    }
  } omit {
    xBBAaAaAa.T
    xAaBBBBBB.T
    xAaBBBBAa.T
    xAaBBAaBB.T
    xAaBBAaAa.T
  }
}
