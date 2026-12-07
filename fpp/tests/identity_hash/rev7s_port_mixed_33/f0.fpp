# a command pattern whose explicit targets all lack the port
passive component C {
  sync input port i: P
}
passive component S {
  sync input port regIn: [50] Fw.CmdReg
  output port cmdOut: [50] Fw.Cmd
  sync input port respIn: [50] Fw.CmdResponse
}
instance s: S base id 0x10
instance xAaBBBBAa: C base id 256
instance q15_long_name_for_ordering: C base id 512
instance xBBBBAaAa: C base id 768
instance xAaAaAaBB: C base id 1024
instance xBBAaAaBB: C base id 1280
instance q11_long_name_for_ordering: C base id 1536
instance q6_long_name_for_ordering: C base id 1792
instance q5_long_name_for_ordering: C base id 2048
instance q12_long_name_for_ordering: C base id 2304
instance q10_long_name_for_ordering: C base id 2560
instance xBBBBBBBB: C base id 2816
instance q0_long_name_for_ordering: C base id 3072
instance xBBAaBBAa: C base id 3328
instance q4_long_name_for_ordering: C base id 3584
instance q13_long_name_for_ordering: C base id 3840
instance xBBBBBBAa: C base id 4096
instance q8_long_name_for_ordering: C base id 4352
instance q1_long_name_for_ordering: C base id 4608
instance q2_long_name_for_ordering: C base id 4864
instance xBBAaBBBB: C base id 5120
instance q7_long_name_for_ordering: C base id 5376
instance xBBAaAaAa: C base id 5632
instance xBBBBAaBB: C base id 5888
instance q9_long_name_for_ordering: C base id 6144
instance xAaAaBBAa: C base id 6400
instance q14_long_name_for_ordering: C base id 6656
instance xAaAaBBBB: C base id 6912
instance q3_long_name_for_ordering: C base id 7168
instance q16_long_name_for_ordering: C base id 7424
instance xAaAaAaAa: C base id 7680
instance xAaBBAaAa: C base id 7936
instance xAaBBBBBB: C base id 8192
instance xAaBBAaBB: C base id 8448
topology T {
  instance s
  instance xAaBBBBAa
  instance q15_long_name_for_ordering
  instance xBBBBAaAa
  instance xAaAaAaBB
  instance xBBAaAaBB
  instance q11_long_name_for_ordering
  instance q6_long_name_for_ordering
  instance q5_long_name_for_ordering
  instance q12_long_name_for_ordering
  instance q10_long_name_for_ordering
  instance xBBBBBBBB
  instance q0_long_name_for_ordering
  instance xBBAaBBAa
  instance q4_long_name_for_ordering
  instance q13_long_name_for_ordering
  instance xBBBBBBAa
  instance q8_long_name_for_ordering
  instance q1_long_name_for_ordering
  instance q2_long_name_for_ordering
  instance xBBAaBBBB
  instance q7_long_name_for_ordering
  instance xBBAaAaAa
  instance xBBBBAaBB
  instance q9_long_name_for_ordering
  instance xAaAaBBAa
  instance q14_long_name_for_ordering
  instance xAaAaBBBB
  instance q3_long_name_for_ordering
  instance q16_long_name_for_ordering
  instance xAaAaAaAa
  instance xAaBBAaAa
  instance xAaBBBBBB
  instance xAaBBAaBB
  command connections instance s {
    xAaBBBBAa
    q15_long_name_for_ordering
    xBBBBAaAa
    xAaAaAaBB
    xBBAaAaBB
    q11_long_name_for_ordering
    q6_long_name_for_ordering
    q5_long_name_for_ordering
    q12_long_name_for_ordering
    q10_long_name_for_ordering
    xBBBBBBBB
    q0_long_name_for_ordering
    xBBAaBBAa
    q4_long_name_for_ordering
    q13_long_name_for_ordering
    xBBBBBBAa
    q8_long_name_for_ordering
    q1_long_name_for_ordering
    q2_long_name_for_ordering
    xBBAaBBBB
    q7_long_name_for_ordering
    xBBAaAaAa
    xBBBBAaBB
    q9_long_name_for_ordering
    xAaAaBBAa
    q14_long_name_for_ordering
    xAaAaBBBB
    q3_long_name_for_ordering
    q16_long_name_for_ordering
    xAaAaAaAa
    xAaBBAaAa
    xAaBBBBBB
    xAaBBAaBB
  }
}
