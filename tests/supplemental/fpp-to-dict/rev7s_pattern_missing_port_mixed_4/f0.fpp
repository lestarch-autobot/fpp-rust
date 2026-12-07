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
instance xAa: C base id 512
instance q0_long_name_for_ordering: C base id 768
instance xBB: C base id 1024
topology T {
  instance s
  instance q1_long_name_for_ordering
  instance xAa
  instance q0_long_name_for_ordering
  instance xBB
  command connections instance s {
    q1_long_name_for_ordering
    xAa
    q0_long_name_for_ordering
    xBB
  }
}
