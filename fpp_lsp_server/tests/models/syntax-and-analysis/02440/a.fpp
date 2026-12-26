module R0 {
constant c = { a = 1, a = 2 }
}
type Q_1 = string size
module R2 {
passive component C { telemetry port t
 time get port g
 telemetry ch: U32 }
instance i: C base id 1
topology T { instance i
 telemetry packets P { packet A id 1 group 1 { i.ch } } }
}
module R3 {
struct Q { a: U32,, }
}
