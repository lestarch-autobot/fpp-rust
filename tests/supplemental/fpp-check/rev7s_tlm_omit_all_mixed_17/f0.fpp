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
instance xAaAaAa: C base id 256
instance q4_long_name_for_ordering: C base id 512
instance q6_long_name_for_ordering: C base id 768
instance q7_long_name_for_ordering: C base id 1024
instance q3_long_name_for_ordering: C base id 1280
instance xBBAaAa: C base id 1536
instance xBBAaBB: C base id 1792
instance q5_long_name_for_ordering: C base id 2048
instance xBBBBAa: C base id 2304
instance xBBBBBB: C base id 2560
instance q2_long_name_for_ordering: C base id 2816
instance q0_long_name_for_ordering: C base id 3072
instance q1_long_name_for_ordering: C base id 3328
instance q8_long_name_for_ordering: C base id 3584
instance xAaAaBB: C base id 3840
instance xAaBBBB: C base id 4096
instance xAaBBAa: C base id 4352
deployment topology T {
  instance xAaAaAa
  instance q4_long_name_for_ordering
  instance q6_long_name_for_ordering
  instance q7_long_name_for_ordering
  instance q3_long_name_for_ordering
  instance xBBAaAa
  instance xBBAaBB
  instance q5_long_name_for_ordering
  instance xBBBBAa
  instance xBBBBBB
  instance q2_long_name_for_ordering
  instance q0_long_name_for_ordering
  instance q1_long_name_for_ordering
  instance q8_long_name_for_ordering
  instance xAaAaBB
  instance xAaBBBB
  instance xAaBBAa
  telemetry packets Pk {
    packet P0 id 0 group 0 {
      q5_long_name_for_ordering.T
      xBBAaBB.T
      xBBAaAa.T
      q3_long_name_for_ordering.T
      q7_long_name_for_ordering.T
      q6_long_name_for_ordering.T
      q4_long_name_for_ordering.T
      xAaAaAa.T
    }
  } omit {
    xAaBBAa.T
    xAaBBBB.T
    xAaAaBB.T
    q8_long_name_for_ordering.T
    q1_long_name_for_ordering.T
    q0_long_name_for_ordering.T
    q2_long_name_for_ordering.T
    xBBBBBB.T
    xBBBBAa.T
  }
}
