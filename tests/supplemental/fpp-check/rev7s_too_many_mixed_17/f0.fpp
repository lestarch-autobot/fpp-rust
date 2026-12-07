# every instance has an output port connected twice at the same number
passive component C {
  output port o: [2] P
  sync input port i: P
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
  connections G {
    xAaAaAa.o[0] -> xAaAaAa.i
    xAaAaAa.o[0] -> xAaBBAa.i
    q4_long_name_for_ordering.o[0] -> xAaAaAa.i
    q4_long_name_for_ordering.o[0] -> xAaBBAa.i
    q6_long_name_for_ordering.o[0] -> xAaAaAa.i
    q6_long_name_for_ordering.o[0] -> xAaBBAa.i
    q7_long_name_for_ordering.o[0] -> xAaAaAa.i
    q7_long_name_for_ordering.o[0] -> xAaBBAa.i
    q3_long_name_for_ordering.o[0] -> xAaAaAa.i
    q3_long_name_for_ordering.o[0] -> xAaBBAa.i
    xBBAaAa.o[0] -> xAaAaAa.i
    xBBAaAa.o[0] -> xAaBBAa.i
    xBBAaBB.o[0] -> xAaAaAa.i
    xBBAaBB.o[0] -> xAaBBAa.i
    q5_long_name_for_ordering.o[0] -> xAaAaAa.i
    q5_long_name_for_ordering.o[0] -> xAaBBAa.i
    xBBBBAa.o[0] -> xAaAaAa.i
    xBBBBAa.o[0] -> xAaBBAa.i
    xBBBBBB.o[0] -> xAaAaAa.i
    xBBBBBB.o[0] -> xAaBBAa.i
    q2_long_name_for_ordering.o[0] -> xAaAaAa.i
    q2_long_name_for_ordering.o[0] -> xAaBBAa.i
    q0_long_name_for_ordering.o[0] -> xAaAaAa.i
    q0_long_name_for_ordering.o[0] -> xAaBBAa.i
    q1_long_name_for_ordering.o[0] -> xAaAaAa.i
    q1_long_name_for_ordering.o[0] -> xAaBBAa.i
    q8_long_name_for_ordering.o[0] -> xAaAaAa.i
    q8_long_name_for_ordering.o[0] -> xAaBBAa.i
    xAaAaBB.o[0] -> xAaAaAa.i
    xAaAaBB.o[0] -> xAaBBAa.i
    xAaBBBB.o[0] -> xAaAaAa.i
    xAaBBBB.o[0] -> xAaBBAa.i
    xAaBBAa.o[0] -> xAaAaAa.i
    xAaBBAa.o[0] -> xAaBBAa.i
  }
}
