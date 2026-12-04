instance c1: C base id 0x100
instance c2: C base id 0x200
instance c3: C base id 0x300

@ Four omitted channels, with equal names in several instances: the
@ reference keeps the order of the omit list among equal names.
deployment topology T {
  instance c1
  instance c2
  instance c3
  telemetry packets P {
    packet P1 group 0 {
      c1.T1
      c1.T2
      c1.T3
      c2.T3
      c3.T3
    }
  } omit {
    c3.T2
    c3.T1
    c2.T1
    c2.T2
  }
}
