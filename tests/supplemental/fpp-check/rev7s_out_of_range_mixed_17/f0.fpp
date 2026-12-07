# every instance has more connections than ports: automatic numbering fails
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
  connections G0 {
    xAaAaAa.o -> xAaAaAa.i
    xAaAaAa.o -> q4_long_name_for_ordering.i
    xAaAaAa.o -> q6_long_name_for_ordering.i
  }
  connections G1 {
    q4_long_name_for_ordering.o -> xAaAaAa.i
    q4_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q4_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G2 {
    q6_long_name_for_ordering.o -> xAaAaAa.i
    q6_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q6_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G3 {
    q7_long_name_for_ordering.o -> xAaAaAa.i
    q7_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q7_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G4 {
    q3_long_name_for_ordering.o -> xAaAaAa.i
    q3_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q3_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G5 {
    xBBAaAa.o -> xAaAaAa.i
    xBBAaAa.o -> q4_long_name_for_ordering.i
    xBBAaAa.o -> q6_long_name_for_ordering.i
  }
  connections G6 {
    xBBAaBB.o -> xAaAaAa.i
    xBBAaBB.o -> q4_long_name_for_ordering.i
    xBBAaBB.o -> q6_long_name_for_ordering.i
  }
  connections G7 {
    q5_long_name_for_ordering.o -> xAaAaAa.i
    q5_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q5_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G8 {
    xBBBBAa.o -> xAaAaAa.i
    xBBBBAa.o -> q4_long_name_for_ordering.i
    xBBBBAa.o -> q6_long_name_for_ordering.i
  }
  connections G9 {
    xBBBBBB.o -> xAaAaAa.i
    xBBBBBB.o -> q4_long_name_for_ordering.i
    xBBBBBB.o -> q6_long_name_for_ordering.i
  }
  connections G10 {
    q2_long_name_for_ordering.o -> xAaAaAa.i
    q2_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q2_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G11 {
    q0_long_name_for_ordering.o -> xAaAaAa.i
    q0_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q0_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G12 {
    q1_long_name_for_ordering.o -> xAaAaAa.i
    q1_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q1_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G13 {
    q8_long_name_for_ordering.o -> xAaAaAa.i
    q8_long_name_for_ordering.o -> q4_long_name_for_ordering.i
    q8_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections G14 {
    xAaAaBB.o -> xAaAaAa.i
    xAaAaBB.o -> q4_long_name_for_ordering.i
    xAaAaBB.o -> q6_long_name_for_ordering.i
  }
  connections G15 {
    xAaBBBB.o -> xAaAaAa.i
    xAaBBBB.o -> q4_long_name_for_ordering.i
    xAaBBBB.o -> q6_long_name_for_ordering.i
  }
  connections G16 {
    xAaBBAa.o -> xAaAaAa.i
    xAaBBAa.o -> q4_long_name_for_ordering.i
    xAaBBAa.o -> q6_long_name_for_ordering.i
  }
}
