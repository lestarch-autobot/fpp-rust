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
instance q2_long_name_for_ordering: C base id 256
instance xBB: C base id 512
instance xAa: C base id 768
instance q1_long_name_for_ordering: C base id 1024
instance q0_long_name_for_ordering: C base id 1280
topology T {
  instance s
  instance q2_long_name_for_ordering
  instance xBB
  instance xAa
  instance q1_long_name_for_ordering
  instance q0_long_name_for_ordering
  command connections instance s {
    q2_long_name_for_ordering
    xBB
    xAa
    q1_long_name_for_ordering
    q0_long_name_for_ordering
  }
}
