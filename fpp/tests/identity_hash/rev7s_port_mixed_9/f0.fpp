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
instance q1_long_name_for_ordering: C base id 256
instance xBBAa: C base id 512
instance xBBBB: C base id 768
instance xAaBB: C base id 1024
instance q3_long_name_for_ordering: C base id 1280
instance q2_long_name_for_ordering: C base id 1536
instance q4_long_name_for_ordering: C base id 1792
instance xAaAa: C base id 2048
instance q0_long_name_for_ordering: C base id 2304
topology T {
  instance s
  instance q1_long_name_for_ordering
  instance xBBAa
  instance xBBBB
  instance xAaBB
  instance q3_long_name_for_ordering
  instance q2_long_name_for_ordering
  instance q4_long_name_for_ordering
  instance xAaAa
  instance q0_long_name_for_ordering
  command connections instance s {
    q1_long_name_for_ordering
    xBBAa
    xBBBB
    xAaBB
    q3_long_name_for_ordering
    q2_long_name_for_ordering
    q4_long_name_for_ordering
    xAaAa
    q0_long_name_for_ordering
  }
}
