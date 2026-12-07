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
instance Y0: C base id 512
instance ba: C base id 768
instance cA: C base id 1024
instance Xa: C base id 1280
instance a0: C base id 1536
instance aA: C base id 1792
instance Z_: C base id 2048
instance __: C base id 2304
topology T {
  instance s
  instance ca
  instance Y0
  instance ba
  instance cA
  instance Xa
  instance a0
  instance aA
  instance Z_
  instance __
  command connections instance s {
    ca
    Y0
    ba
    cA
    Xa
    a0
    aA
    Z_
    __
  }
}
