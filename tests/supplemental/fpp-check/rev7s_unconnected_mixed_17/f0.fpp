# no port is connected: fpp-check -u lists them
passive component C {
  output port oxAaAaAa: [3] P
  sync input port ixAaAaAa: P
  output port oq4_long_name_for_ordering: [3] P
  sync input port iq4_long_name_for_ordering: P
  output port oq6_long_name_for_ordering: [3] P
  sync input port iq6_long_name_for_ordering: P
  output port oq7_long_name_for_ordering: [3] P
  sync input port iq7_long_name_for_ordering: P
  output port oq3_long_name_for_ordering: [3] P
  sync input port iq3_long_name_for_ordering: P
  output port oxBBAaAa: [3] P
  sync input port ixBBAaAa: P
  output port oxBBAaBB: [3] P
  sync input port ixBBAaBB: P
  output port oq5_long_name_for_ordering: [3] P
  sync input port iq5_long_name_for_ordering: P
  output port oxBBBBAa: [3] P
  sync input port ixBBBBAa: P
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
