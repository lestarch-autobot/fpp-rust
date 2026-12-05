type Q1
type Q2
type Q3
constant q4 = -(-1) + 2 * 3
constant q5 = (((1)))
constant q6 = {a=1}.a
module Fw { port Time; port Tlm }
passive component C { telemetry port tlmOut
 time get port timeGetOut
 telemetry n0: U32 id 8
 telemetry n1: U32 id 118
 telemetry n2: U32 id 1310920
 telemetry n3: U32 id 1769772
 telemetry n4: U32 id 917904
 telemetry n5: U32 id 527
 telemetry BBBB6: U32 id 628
 telemetry n7: U32 id 707
 telemetry AaAa8: U32 id 1049376
 telemetry n9: U32 id 921
 telemetry n10: U32 id 918504
 telemetry n11: U32 id 1901644
 telemetry n12: U32 id 722096
}
instance c: C base id 0x100
instance d: C base id 0x20000000
topology T { instance c
 instance d
 telemetry packets P { packet A id 0 group 0 { } } omit { } }
module E7 {}
