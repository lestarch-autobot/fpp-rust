instance a: C base id 0x100
instance b: C base id 0x200
instance c: C base id 0x300
instance d: C base id 0x400
instance e: C base id 0x500
deployment topology Top {
  instance a
  instance b
  instance c
  instance d
  instance e
  telemetry packets P {
    packet P1 id 0 group 0 { a.U }
  } omit {
    a.T, b.T, c.T, d.T, e.T, b.U, c.U, d.U, e.U
  }
}
