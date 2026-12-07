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
instance b_: C base id 256
instance Z0: C base id 512
instance a: C base id 768
instance X: C base id 1024
instance X_: C base id 1280
topology T {
  instance s
  instance b_
  instance Z0
  instance a
  instance X
  instance X_
  command connections instance s {
    b_
    Z0
    a
    X
    X_
  }
}
