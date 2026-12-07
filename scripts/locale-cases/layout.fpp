port P
passive component C {
  output port pOut: [8] P
  sync input port pIn: [8] P
}
module M {
  instance c1: C base id 0x100
  module N {
    instance c2: C base id 0x200
    topology Inner {
      instance c1
      instance c2
      connections Zeta {
        c2.pOut[2] -> c1.pIn
        c1.pOut -> c2.pIn[1]
        c1.pOut -> c2.pIn
      }
      connections Alpha {
        c1.pOut[1] -> c1.pIn[2]
      }
      connections Empty {
      }
    }
  }
  topology T {
    import N.Inner
    instance c1
    connections Alpha {
      c1.pOut -> c1.pIn
    }
  }
}
topology Unconnected {
}
