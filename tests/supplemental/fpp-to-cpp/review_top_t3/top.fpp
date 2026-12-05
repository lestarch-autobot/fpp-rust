# Telemetry packet sets: implicit/explicit ids, constants, expressions, repeated channels, omit all, empty sets
constant G = 3
constant ID = 10
instance a1: N.Active base id 0x100 queue size 1
instance a2: N.Active base id 0x200 queue size 1
instance q1: N.Queued base id 0x300 queue size 1
instance pas: N.Passive base id 0x400
deployment topology Tp {
  instance a1
  instance a2
  instance q1
  instance pas
  telemetry packets $packet {
    packet $P1 id ID + 1 group G {
      a1.T1, a1.T1
      a1.T2, a2.T2
    }
    @ annotated packet
    packet P2 group G * 2 { q1.T5 }
    packet P0 id 0 group 0 { a1.T3 }
    packet P3 group 0xFF { a2.T3, q1.T3, a1.T3 }
    packet P4 id 0xFFFF group 1 { a1.T6 }
    packet P5 group 1 { a2.T6 }
  } omit {
    a1.T4, a1.T5
    a2.T1, a2.T4
    a2.T5
    q1.T1
    q1.T2, q1.T4
    q1.T6
  }
  telemetry packets OmitAll {
  } omit {
    a1.T1, a1.T2, a1.T3, a1.T4, a1.T5, a1.T6
    a2.T1, a2.T2, a2.T3, a2.T4, a2.T5, a2.T6
    q1.T1, q1.T2, q1.T3, q1.T4, q1.T5, q1.T6
  }
  telemetry packets lower_case_set {
    packet p group 0 {
    a1.T1, a1.T2, a1.T3, a1.T4, a1.T5, a1.T6
    a2.T1, a2.T2, a2.T3, a2.T4, a2.T5, a2.T6
    q1.T1, q1.T2, q1.T3, q1.T4, q1.T5, q1.T6
    }
    packet q id 100 group 0 { }
    packet r group 2147483647 { }
  }
}
deployment topology NoChannels {
  instance pas
  telemetry packets Empty { }
}
deployment topology TwoOmits {
  instance a1
  instance q1
  telemetry packets S {
    packet P group 0 { a1.T1, a1.T2, a1.T3, a1.T4, a1.T5, a1.T6, q1.T1, q1.T2, q1.T3, q1.T4 }
  } omit { q1.T6, q1.T5 }
}
