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
instance xAaAaAaAaAa: C base id 256
instance xAaAaAaAaBB: C base id 512
instance xAaAaAaBBAa: C base id 768
instance xAaAaAaBBBB: C base id 1024
instance xAaAaBBAaAa: C base id 1280
instance xAaAaBBAaBB: C base id 1536
instance xAaAaBBBBAa: C base id 1792
instance xAaAaBBBBBB: C base id 2048
instance xAaBBAaAaAa: C base id 2304
instance xAaBBAaAaBB: C base id 2560
instance xAaBBAaBBAa: C base id 2816
instance xAaBBAaBBBB: C base id 3072
instance xAaBBBBAaAa: C base id 3328
instance xAaBBBBAaBB: C base id 3584
instance xAaBBBBBBAa: C base id 3840
instance xAaBBBBBBBB: C base id 4096
instance xBBAaAaAaAa: C base id 4352
topology T {
  instance s
  instance xAaAaAaAaAa
  instance xAaAaAaAaBB
  instance xAaAaAaBBAa
  instance xAaAaAaBBBB
  instance xAaAaBBAaAa
  instance xAaAaBBAaBB
  instance xAaAaBBBBAa
  instance xAaAaBBBBBB
  instance xAaBBAaAaAa
  instance xAaBBAaAaBB
  instance xAaBBAaBBAa
  instance xAaBBAaBBBB
  instance xAaBBBBAaAa
  instance xAaBBBBAaBB
  instance xAaBBBBBBAa
  instance xAaBBBBBBBB
  instance xBBAaAaAaAa
  command connections instance s {
    xAaAaAaAaAa
    xAaAaAaAaBB
    xAaAaAaBBAa
    xAaAaAaBBBB
    xAaAaBBAaAa
    xAaAaBBAaBB
    xAaAaBBBBAa
    xAaAaBBBBBB
    xAaBBAaAaAa
    xAaBBAaAaBB
    xAaBBAaBBAa
    xAaBBAaBBBB
    xAaBBBBAaAa
    xAaBBBBAaBB
    xAaBBBBBBAa
    xAaBBBBBBBB
    xBBAaAaAaAa
  }
}
