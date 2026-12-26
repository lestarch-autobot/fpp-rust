constant é = 1
module R1 {
enum Q { }
}
module R2 {
passive component C { telemetry port t
 time get port g
 telemetry ch: U32 }
instance i: C base id 1
deployment topology T { instance i
 telemetry packets P { packet A id 1 group 1 { i.ch
 i.nosuch } } }
}
module R3 {
constant c = 1.5
}
