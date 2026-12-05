constant k0 = [0, 2]
constant k1 = [1, 2]
port P
passive component CMatch {
  sync input port pIn: [12] P
  output port pOut: [12] P
  match pIn with pOut
}
passive component C2 {
  sync input port pIn: P
  output port pOut: P
}
instance cm: CMatch base id 0x100
instance c7: C2 base id 2304
instance c1: C2 base id 768
instance c4: C2 base id 1536
instance c9: C2 base id 2816
instance c3: C2 base id 1280
instance c11: C2 base id 3328
instance c0: C2 base id 512
instance c6: C2 base id 2048
instance c2: C2 base id 1024
instance c5: C2 base id 1792
instance c8: C2 base id 2560
instance c10: C2 base id 3072
topology Top {
  instance cm
  instance c0
  instance c1
  instance c2
  instance c3
  instance c4
  instance c5
  instance c6
  instance c7
  instance c8
  instance c9
  instance c10
  instance c11
  connections P {
    cm.pOut -> c2.pIn
    cm.pOut -> c7.pIn
    cm.pOut -> c6.pIn
    cm.pOut -> c10.pIn
    cm.pOut -> c1.pIn
    cm.pOut -> c4.pIn
    cm.pOut -> c5.pIn
    cm.pOut -> c0.pIn
    cm.pOut -> c8.pIn
    cm.pOut -> c3.pIn
    cm.pOut -> c9.pIn
    cm.pOut -> c11.pIn
    c3.pOut -> cm.pIn
    c0.pOut -> cm.pIn
    c9.pOut -> cm.pIn
    c11.pOut -> cm.pIn
    c1.pOut -> cm.pIn
  }
}
