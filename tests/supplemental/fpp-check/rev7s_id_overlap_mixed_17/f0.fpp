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
instance xAaAaAa: C base id 0x100
instance q4_long_name_for_ordering: C base id 0x100
instance q6_long_name_for_ordering: C base id 0x100
instance q7_long_name_for_ordering: C base id 0x100
instance q3_long_name_for_ordering: C base id 0x100
instance xBBAaAa: C base id 0x100
instance xBBAaBB: C base id 0x100
instance q5_long_name_for_ordering: C base id 0x100
instance xBBBBAa: C base id 0x100
instance xBBBBBB: C base id 0x100
instance q2_long_name_for_ordering: C base id 0x100
instance q0_long_name_for_ordering: C base id 0x100
instance q1_long_name_for_ordering: C base id 0x100
instance q8_long_name_for_ordering: C base id 0x100
instance xAaAaBB: C base id 0x100
instance xAaBBBB: C base id 0x100
instance xAaBBAa: C base id 0x100
topology T {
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
}
