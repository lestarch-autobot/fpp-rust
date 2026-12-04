constant q1 = [ 1 , 2 ]
module Fw { port Time; port Tlm }
passive component C { telemetry port tlmOut
 time get port timeGetOut
 telemetry BBBB0: U32 id 1310720
 telemetry n1: U32 id 196708
 telemetry BBAa2: U32 id 1441992
 telemetry Aa3: U32 id 1835308
}
instance c: C base id 0x100
instance d: C base id 0x10000000
topology T { instance c
 instance d
 telemetry packets P { packet A id 0 group 0 { } } omit { } }
