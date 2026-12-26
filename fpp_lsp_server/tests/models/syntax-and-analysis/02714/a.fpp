module R0 {
passive component C { sync input port p: serial
 match p with q }
}
module R1 {
constant q = 1 +
}
module R2 {
passive component C { telemetry port t
 time get port g
 telemetry ch: U32 }
instance i: C base id 1
topology T { instance i
 telemetry packets P { packet A id 1 group 1 { i.ch } } }
}
constant c_3 = -"x"
