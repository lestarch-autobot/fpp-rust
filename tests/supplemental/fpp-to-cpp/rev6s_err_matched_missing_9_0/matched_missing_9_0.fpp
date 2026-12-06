module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Log
 port LogText
 port Tlm
 port Time
 port PrmGet
 port PrmSet
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet }
type FwSizeStoreType = U16
type FwEnumStoreType = I32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U32
type FwTlmPacketizeIdType = U16
type FwIndexType = I32
type FwQueuePriorityType = U32
type FwTaskPriorityType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
port P
passive component A {
  output port o: [11] P
  sync input port i: [11] P
  match o with i
}
passive component B { sync input port i: P
 output port o: P }
instance a: A base id 0x100
instance b_P0w5: B base id 0x1000
instance b_gHNSYf9MJUB: B base id 0x1100
instance b_1JxQaeR80: B base id 0x1200
instance b_ZV3: B base id 0x1300
instance b_lEUFQbDC: B base id 0x1400
instance b_Mx5ne3Clxt3M: B base id 0x1500
instance b_f3SG: B base id 0x1600
instance b_HYzCsE6: B base id 0x1700
instance b_18Rs: B base id 0x1800
topology T {
  instance a
  instance b_P0w5
  instance b_gHNSYf9MJUB
  instance b_1JxQaeR80
  instance b_ZV3
  instance b_lEUFQbDC
  instance b_Mx5ne3Clxt3M
  instance b_f3SG
  instance b_HYzCsE6
  instance b_18Rs
  connections G {
    a.o -> b_P0w5.i
    b_P0w5.o -> a.i
    a.o -> b_gHNSYf9MJUB.i
    b_gHNSYf9MJUB.o -> a.i
    a.o -> b_1JxQaeR80.i
    b_1JxQaeR80.o -> a.i
    a.o -> b_ZV3.i
    a.o -> b_lEUFQbDC.i
    b_lEUFQbDC.o -> a.i
    a.o -> b_Mx5ne3Clxt3M.i
    b_Mx5ne3Clxt3M.o -> a.i
    a.o -> b_f3SG.i
    a.o -> b_HYzCsE6.i
    b_HYzCsE6.o -> a.i
    b_18Rs.o -> a.i
  }
}
