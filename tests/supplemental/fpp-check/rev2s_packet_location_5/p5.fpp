module Fw { port Time; port Tlm }
passive component C {
  time get port timeGetOut
  telemetry port tlmOut
  telemetry T0: U32
  telemetry T1: U32
  telemetry T2: U32
  telemetry T3: U32
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets P {
    packet P0 id 80 group 0 { c.T0 }
    packet P1 id 33 group 0 { c.T1 }
    packet P2 id 95 group 0 { c.T1 }
    packet P3 id 46 group 0 { c.T0 }
    packet P4 id 89 group 0 { c.T1 }
    packet P5 id 84 group 0 { c.T1 }
    packet P6 id 68 group 0 { c.T1 }
  } omit { c.T0, c.T2, c.T3 }
}
