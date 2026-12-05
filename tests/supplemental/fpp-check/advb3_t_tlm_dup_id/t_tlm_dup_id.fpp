module Fw {
port Time(ref t: U32)
port Tlm(ident: U32) }
passive component A {
  time get port t
  telemetry port tl
  telemetry X: U32
}
instance a: A base id 0x100
deployment topology T {
  instance a
  telemetry packets P {
    packet P1 id 1 group 1 { a.X }
    packet P2 id 0 group 1 { a.X }
    packet P3 group 1 { a.X }
  }
}
