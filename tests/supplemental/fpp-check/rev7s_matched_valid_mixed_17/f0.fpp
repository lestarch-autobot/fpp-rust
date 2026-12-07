# valid: matched ports to 8 peers each, automatic numbering
passive component C {
  output port o: [40] P
  sync input port i: [40] P
  match o with i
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
    xAaAaAa.o -> xAaBBAa.i
    xAaBBAa.o -> xAaAaAa.i
    xAaAaAa.o -> xAaBBBB.i
    xAaBBBB.o -> xAaAaAa.i
    xAaAaAa.o -> xAaAaBB.i
    xAaAaBB.o -> xAaAaAa.i
    xAaAaAa.o -> q8_long_name_for_ordering.i
    q8_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> q1_long_name_for_ordering.i
    q1_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> q0_long_name_for_ordering.i
    q0_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> q2_long_name_for_ordering.i
    q2_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> xBBBBBB.i
    xBBBBBB.o -> xAaAaAa.i
    xAaAaAa.o -> xBBBBAa.i
    xBBBBAa.o -> xAaAaAa.i
    xAaAaAa.o -> q5_long_name_for_ordering.i
    q5_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> xBBAaBB.i
    xBBAaBB.o -> xAaAaAa.i
    xAaAaAa.o -> xBBAaAa.i
    xBBAaAa.o -> xAaAaAa.i
    xAaAaAa.o -> q3_long_name_for_ordering.i
    q3_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> q7_long_name_for_ordering.i
    q7_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> q6_long_name_for_ordering.i
    q6_long_name_for_ordering.o -> xAaAaAa.i
    xAaAaAa.o -> q4_long_name_for_ordering.i
    q4_long_name_for_ordering.o -> xAaAaAa.i
  }
}
