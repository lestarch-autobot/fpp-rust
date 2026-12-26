module R0 {
passive component C { telemetry port t
 time get port g
 telemetry ch: U32 }
instance i: C base id 1
deployment topology T { instance i
 telemetry packets P { packet A id 1 group 1 { i.ch
 i.nosuch } } }
}
module R1 {
constant a = b
constant b = a
}
module R2 {
passive component C { sync input port p: CP
 output port o: CP }
port CP
instance i: C base id 1
instance i: C base id 2
}
module R3 {
constant q = 
}
