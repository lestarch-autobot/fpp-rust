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
instance XA: C base id 256
instance Y0: C base id 512
instance c_: C base id 768
instance Ya: C base id 1024
instance ca: C base id 1280
instance cA: C base id 1536
instance aA: C base id 1792
instance b: C base id 2048
instance Z_: C base id 2304
instance YA: C base id 2560
instance X: C base id 2816
instance X0: C base id 3072
instance Z0: C base id 3328
instance a: C base id 3584
instance _0: C base id 3840
instance bA: C base id 4096
instance a0: C base id 4352
instance Z: C base id 4608
instance ZA: C base id 4864
instance _a: C base id 5120
instance a_: C base id 5376
instance X_: C base id 5632
instance ba: C base id 5888
instance Za: C base id 6144
instance b0: C base id 6400
instance _A: C base id 6656
instance Y_: C base id 6912
instance __: C base id 7168
instance c: C base id 7424
instance _: C base id 7680
instance b_: C base id 7936
instance c0: C base id 8192
instance aa: C base id 8448
topology T {
  instance s
  instance XA
  instance Y0
  instance c_
  instance Ya
  instance ca
  instance cA
  instance aA
  instance b
  instance Z_
  instance YA
  instance X
  instance X0
  instance Z0
  instance a
  instance _0
  instance bA
  instance a0
  instance Z
  instance ZA
  instance _a
  instance a_
  instance X_
  instance ba
  instance Za
  instance b0
  instance _A
  instance Y_
  instance __
  instance c
  instance _
  instance b_
  instance c0
  instance aa
  command connections instance s {
    XA
    Y0
    c_
    Ya
    ca
    cA
    aA
    b
    Z_
    YA
    X
    X0
    Z0
    a
    _0
    bA
    a0
    Z
    ZA
    _a
    a_
    X_
    ba
    Za
    b0
    _A
    Y_
    __
    c
    _
    b_
    c0
    aa
  }
}
