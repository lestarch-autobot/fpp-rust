module Fw {
  port Time
  port Tlm
}
passive component C {
  time get port timeGetOut
  telemetry port tlmOut
  telemetry T1: U32
  telemetry T2: U32
  telemetry T3: U32
  telemetry T4: U32
  telemetry T5: U32
  telemetry T6: U32
}
instance c1: C base id 0x100
instance c2: C base id 0x200
deployment topology T {
  instance c1
  instance c2
  telemetry packets P {
    packet P1 group 0 { c1.T1, c2.T6 }
  } omit { c1.T2 }
}
