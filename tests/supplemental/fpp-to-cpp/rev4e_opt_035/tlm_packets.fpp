port P
passive component A { telemetry port t  time get port tg  telemetry X: U32  telemetry Y: F64 }
module Fw { port Tlm port Time }
instance a: A base id 0x10
topology T {
  instance a
  telemetry packets Pk { packet P1 id 1 group 0 { a.X  a.X }  packet P2 id 1 group 1 { a.Y } } omit { a.Y }
}
