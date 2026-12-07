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
instance X0: C base id 256
instance X: C base id 512
instance __: C base id 768
instance b_: C base id 1024
instance b: C base id 1280
instance b0: C base id 1536
instance XA: C base id 1792
instance aa: C base id 2048
instance _0: C base id 2304
instance a0: C base id 2560
instance c: C base id 2816
instance Xa: C base id 3072
instance Y0: C base id 3328
instance _: C base id 3584
instance _A: C base id 3840
instance Ya: C base id 4096
instance _a: C base id 4352
topology T {
  instance s
  instance X0
  instance X
  instance __
  instance b_
  instance b
  instance b0
  instance XA
  instance aa
  instance _0
  instance a0
  instance c
  instance Xa
  instance Y0
  instance _
  instance _A
  instance Ya
  instance _a
  command connections instance s {
    X0
    X
    __
    b_
    b
    b0
    XA
    aa
    _0
    a0
    c
    Xa
    Y0
    _
    _A
    Ya
    _a
  }
}
