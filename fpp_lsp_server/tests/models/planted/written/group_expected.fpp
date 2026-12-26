module Fw {
  port Time
  port Tlm
}
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry T: U32
}
instance c: C base id 0x100
deployment topology T {
  instance c
  telemetry packets P {
    packet A id 1 { c.T }
  }
}
