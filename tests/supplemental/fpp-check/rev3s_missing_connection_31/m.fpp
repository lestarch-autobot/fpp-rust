constant k0 = [0, 2]
constant k1 = [1, 2]
constant k2 = [2, 2]
port P
passive component CMatch {
  sync input port pIn: [5] P
  output port pOut: [5] P
  match pIn with pOut
}
passive component C2 {
  sync input port pIn: P
  output port pOut: P
}
instance cm: CMatch base id 0x100
instance c1: C2 base id 768
instance c2: C2 base id 1024
instance c4: C2 base id 1536
instance c3: C2 base id 1280
instance c0: C2 base id 512
topology Top {
  instance cm
  instance c0
  instance c1
  instance c2
  instance c3
  instance c4
  connections P {
    cm.pOut -> c4.pIn
    cm.pOut -> c3.pIn
    cm.pOut -> c2.pIn
    cm.pOut -> c0.pIn
    cm.pOut -> c1.pIn
    c1.pOut -> cm.pIn
  }
}
