passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry A: U32
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets Three {
    packet P9 id 9 group 1 { c.A }
    packet P2 id 2 group 1 { c.A }
    packet P5 id 5 group 1 { c.A }
  }
  telemetry packets Two {
    packet Pb id 0x10000 group 1 { c.A }
    packet Pa id 0 group 1 { c.A }
  }
  telemetry packets Six {
    packet P60 id 60 group 1 { c.A }
    packet P7 id 7 group 1 { c.A }
    packet P33 id 33 group 2 { c.A }
    packet P1 id 1 group 1 { c.A }
    packet P65536 id 65535 group 1 { c.A }
    packet P32 id 32 group 1 { c.A }
  }
  telemetry packets Auto {
    packet Pz group 1 { c.A }
    packet Py id 50 group 1 { c.A }
    packet Px group 1 { c.A }
    packet Pw id 100 group 1 { c.A }
    packet Pv group 1 { c.A }
  }
}
