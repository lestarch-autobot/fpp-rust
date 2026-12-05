module Svc {
port Ping(key: U32) }
passive component A {
sync input port pingIn: Svc.Ping
output port pingOut: Svc.Ping }
passive component H {
sync input port pingIn: [2] Svc.Ping
output port pingOut: [2] Svc.Ping }
passive component H2 {
sync input port pingIn: [2] Svc.Ping
output port pingOut: [3] Svc.Ping }
instance a: A base id 0
instance b: A base id 1
instance h: H base id 2
instance h2: H2 base id 3
topology T {
  instance a
  instance b
  instance h
  health connections instance h
}
topology T2 {
  instance a
  instance h2
  health connections instance h2
}
