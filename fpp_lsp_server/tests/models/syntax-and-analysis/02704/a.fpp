module R0 {
state machine Q { initial enter }
}
module R1 {
type Q = string size
}
module R2 {
passive component C { telemetry port t
 time get port g
 telemetry ch: U32 }
instance i: C base id 1
topology T { instance i
 telemetry packets P { packet A id 1 group 1 { i.ch } } }
}
passive component C_3 { async input port p_3: CP_3 }
port CP_3
