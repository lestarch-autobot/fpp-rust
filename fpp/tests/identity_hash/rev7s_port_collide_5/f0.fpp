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
instance xAaAaAa: C base id 256
instance xAaAaBB: C base id 512
instance xAaBBAa: C base id 768
instance xAaBBBB: C base id 1024
instance xBBAaAa: C base id 1280
topology T {
  instance s
  instance xAaAaAa
  instance xAaAaBB
  instance xAaBBAa
  instance xAaBBBB
  instance xBBAaAa
  command connections instance s {
    xAaAaAa
    xAaAaBB
    xAaBBAa
    xAaBBBB
    xBBAaAa
  }
}
