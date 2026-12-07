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
instance n0: C base id 256
instance n1: C base id 512
instance n2: C base id 768
instance n3: C base id 1024
instance n4: C base id 1280
instance n5: C base id 1536
instance n6: C base id 1792
instance n7: C base id 2048
instance n8: C base id 2304
instance n9: C base id 2560
instance n10: C base id 2816
instance n11: C base id 3072
instance n12: C base id 3328
instance n13: C base id 3584
instance n14: C base id 3840
instance n15: C base id 4096
instance n16: C base id 4352
topology T {
  instance s
  instance n0
  instance n1
  instance n2
  instance n3
  instance n4
  instance n5
  instance n6
  instance n7
  instance n8
  instance n9
  instance n10
  instance n11
  instance n12
  instance n13
  instance n14
  instance n15
  instance n16
  command connections instance s {
    n0
    n1
    n2
    n3
    n4
    n5
    n6
    n7
    n8
    n9
    n10
    n11
    n12
    n13
    n14
    n15
    n16
  }
}
