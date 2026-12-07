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
instance ca: C base id 256
instance Y_: C base id 512
instance b: C base id 768
instance aA: C base id 1024
topology T {
  instance s
  instance ca
  instance Y_
  instance b
  instance aA
  command connections instance s {
    ca
    Y_
    b
    aA
  }
}
