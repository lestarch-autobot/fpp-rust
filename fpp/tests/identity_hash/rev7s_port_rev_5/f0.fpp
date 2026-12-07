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
instance z005: C base id 256
instance z004: C base id 512
instance z003: C base id 768
instance z002: C base id 1024
instance z001: C base id 1280
topology T {
  instance s
  instance z005
  instance z004
  instance z003
  instance z002
  instance z001
  command connections instance s {
    z005
    z004
    z003
    z002
    z001
  }
}
