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
    packet P0 id 74 group 0 { c.T1 }
    packet P1 id 11 group 0 { c.T1 }
    packet P2 id 63 group 0 { c.T1 }
    packet P3 id 98 group 0 { c.T1 }
    packet P4 id 34 group 0 { c.T1 }
    packet P5 id 5 group 0 { c.T1 }
    packet P6 id 1 group 0 { c.T0 }
    packet P7 id 19 group 0 { c.T0 }
  } omit { c.T0, c.T2, c.T3 }
}
