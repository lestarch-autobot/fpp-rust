instance c1: C base id 0x100
instance c2: C base id 0x200
instance c3: C base id 0x300

@ More than four omitted channels with distinct names: the reference
@ writes them sorted by channel name.
deployment topology T {
  instance c1
  instance c2
  instance c3
  telemetry packets P {
    packet P1 group 0 {
      c1.T1
      c2.T1
      c3.T1
    }
    packet P2 group 1 {
      c2.T2
      c3.T2
      c3.T3
      c1.T3
      c1.T4
      c3.T4
      c2.T5
      c3.T5
      c1.T6
      c2.T6
      c2.T7
      c3.T7
      c1.T8
      c3.T8
    }
  } omit {
    c2.T8
    c1.T7
    c3.T6
    c1.T5
    c2.T4
    c2.T3
    c1.T2
  }
}
