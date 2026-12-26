module R0 {
passive component C { telemetry port t
 time get port g
 telemetry ch: U32 }
instance i: C base id 1
topology T { instance i
 telemetry packets P { packet A id 1 group 1 { i.ch } } }
}
module R1 {
include
}
passive component C_2 { param get port a_2
 param set port b_2
 param P_2: U32 default "s_2" }
array Q_3 = [] U32
