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
packet P1 id 1.5 group 2.5 { a.X }
packet P2 id 65536 group 70000 { a.X } }
}
