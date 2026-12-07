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
instance xAaAaAaAaAaAa: C base id 256
instance xAaAaAaAaAaBB: C base id 512
instance xAaAaAaAaBBAa: C base id 768
instance xAaAaAaAaBBBB: C base id 1024
instance xAaAaAaBBAaAa: C base id 1280
instance xAaAaAaBBAaBB: C base id 1536
instance xAaAaAaBBBBAa: C base id 1792
instance xAaAaAaBBBBBB: C base id 2048
instance xAaAaBBAaAaAa: C base id 2304
instance xAaAaBBAaAaBB: C base id 2560
instance xAaAaBBAaBBAa: C base id 2816
instance xAaAaBBAaBBBB: C base id 3072
instance xAaAaBBBBAaAa: C base id 3328
instance xAaAaBBBBAaBB: C base id 3584
instance xAaAaBBBBBBAa: C base id 3840
instance xAaAaBBBBBBBB: C base id 4096
instance xAaBBAaAaAaAa: C base id 4352
instance xAaBBAaAaAaBB: C base id 4608
instance xAaBBAaAaBBAa: C base id 4864
instance xAaBBAaAaBBBB: C base id 5120
instance xAaBBAaBBAaAa: C base id 5376
instance xAaBBAaBBAaBB: C base id 5632
instance xAaBBAaBBBBAa: C base id 5888
instance xAaBBAaBBBBBB: C base id 6144
instance xAaBBBBAaAaAa: C base id 6400
instance xAaBBBBAaAaBB: C base id 6656
instance xAaBBBBAaBBAa: C base id 6912
instance xAaBBBBAaBBBB: C base id 7168
instance xAaBBBBBBAaAa: C base id 7424
instance xAaBBBBBBAaBB: C base id 7680
instance xAaBBBBBBBBAa: C base id 7936
instance xAaBBBBBBBBBB: C base id 8192
instance xBBAaAaAaAaAa: C base id 8448
topology T {
  instance s
  instance xAaAaAaAaAaAa
  instance xAaAaAaAaAaBB
  instance xAaAaAaAaBBAa
  instance xAaAaAaAaBBBB
  instance xAaAaAaBBAaAa
  instance xAaAaAaBBAaBB
  instance xAaAaAaBBBBAa
  instance xAaAaAaBBBBBB
  instance xAaAaBBAaAaAa
  instance xAaAaBBAaAaBB
  instance xAaAaBBAaBBAa
  instance xAaAaBBAaBBBB
  instance xAaAaBBBBAaAa
  instance xAaAaBBBBAaBB
  instance xAaAaBBBBBBAa
  instance xAaAaBBBBBBBB
  instance xAaBBAaAaAaAa
  instance xAaBBAaAaAaBB
  instance xAaBBAaAaBBAa
  instance xAaBBAaAaBBBB
  instance xAaBBAaBBAaAa
  instance xAaBBAaBBAaBB
  instance xAaBBAaBBBBAa
  instance xAaBBAaBBBBBB
  instance xAaBBBBAaAaAa
  instance xAaBBBBAaAaBB
  instance xAaBBBBAaBBAa
  instance xAaBBBBAaBBBB
  instance xAaBBBBBBAaAa
  instance xAaBBBBBBAaBB
  instance xAaBBBBBBBBAa
  instance xAaBBBBBBBBBB
  instance xBBAaAaAaAaAa
  command connections instance s {
    xAaAaAaAaAaAa
    xAaAaAaAaAaBB
    xAaAaAaAaBBAa
    xAaAaAaAaBBBB
    xAaAaAaBBAaAa
    xAaAaAaBBAaBB
    xAaAaAaBBBBAa
    xAaAaAaBBBBBB
    xAaAaBBAaAaAa
    xAaAaBBAaAaBB
    xAaAaBBAaBBAa
    xAaAaBBAaBBBB
    xAaAaBBBBAaAa
    xAaAaBBBBAaBB
    xAaAaBBBBBBAa
    xAaAaBBBBBBBB
    xAaBBAaAaAaAa
    xAaBBAaAaAaBB
    xAaBBAaAaBBAa
    xAaBBAaAaBBBB
    xAaBBAaBBAaAa
    xAaBBAaBBAaBB
    xAaBBAaBBBBAa
    xAaBBAaBBBBBB
    xAaBBBBAaAaAa
    xAaBBBBAaAaBB
    xAaBBBBAaBBAa
    xAaBBBBAaBBBB
    xAaBBBBBBAaAa
    xAaBBBBBBAaBB
    xAaBBBBBBBBAa
    xAaBBBBBBBBBB
    xBBAaAaAaAaAa
  }
}
