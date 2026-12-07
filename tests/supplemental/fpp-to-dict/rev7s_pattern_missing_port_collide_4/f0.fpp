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
instance xAaAa: C base id 256
instance xAaBB: C base id 512
instance xBBAa: C base id 768
instance xBBBB: C base id 1024
topology T {
  instance s
  instance xAaAa
  instance xAaBB
  instance xBBAa
  instance xBBBB
  command connections instance s {
    xAaAa
    xAaBB
    xBBAa
    xBBBB
  }
}
