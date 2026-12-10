port EP
passive component EC {}
instance ei: EC base id 0x70000000
topology E10 { instance ei
 instance ei }
state machine E9 { }
instance e8: EC base id 0 queue size 10
passive component E7 { async input port p: EP }
interface E6 { sync input port p: EP
 sync input port p: EP }
port E5(a: U32, a: U32)
array E4 = [0] U32
constant e3 = 1 / 0
constant e2 = 1 + "a"
constant e1 = e1
constant e0 = undefinedSym
