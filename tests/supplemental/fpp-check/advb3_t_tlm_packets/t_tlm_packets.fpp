module Fw {
port Time(ref t: U32)
port Tlm(ident: U32) }
passive component A {
  time get port t
  telemetry port tl
  telemetry X: U32
  telemetry Y: U32
  telemetry Z: F64
}
instance a: A base id 0x100
instance b: A base id 0x200
deployment topology T {
  instance a
  instance b
  telemetry packets P {
    packet P1 id 0 group 1 { a.X, a.Y }
    packet P2 group 2 { b.X, b.Y, b.Z, a.X }
  } omit { a.Z }
}
