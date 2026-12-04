instance c1: C base id 0x100
instance c2: C base id 0x200
instance c3: C base id 0x300

@ More than four omitted channels, with equal names in several instances.
@ The reference writes the omitted channels with equal names in the
@ iteration order of a hash set of channel entries. The constant below
@ shifts the AST node identifiers, and with them the order.
deployment topology T {
  instance c1
  instance c2
  instance c3
  telemetry packets P {
    packet P1 group 0 {
      c1.T1
    }
  } omit {
    c3.T1
    c2.T1
    c1.T2
    c2.T2
    c3.T2
    c3.T3
    c1.T3
    c2.T3
  }
}
