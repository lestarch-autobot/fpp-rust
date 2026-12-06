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
  output port o: [19] P
  sync input port i: [19] P
  match o with i
}
passive component B { sync input port i: P
 output port o: P }
instance a: A base id 0x100
instance b14: B base id 0x1000
instance b0: B base id 0x1100
instance b12: B base id 0x1200
instance b8: B base id 0x1300
instance b11: B base id 0x1400
instance b10: B base id 0x1500
instance b5: B base id 0x1600
instance b3: B base id 0x1700
instance b1: B base id 0x1800
instance b4: B base id 0x1900
instance b15: B base id 0x1a00
instance b2: B base id 0x1b00
instance b9: B base id 0x1c00
instance b16: B base id 0x1d00
instance b13: B base id 0x1e00
instance b6: B base id 0x1f00
instance b7: B base id 0x2000
topology T {
  instance a
  instance b14
  instance b0
  instance b12
  instance b8
  instance b11
  instance b10
  instance b5
  instance b3
  instance b1
  instance b4
  instance b15
  instance b2
  instance b9
  instance b16
  instance b13
  instance b6
  instance b7
  connections G {
    a.o -> b14.i
    a.o -> b0.i
    a.o -> b12.i
    b12.o -> a.i
    a.o -> b8.i
    b8.o -> a.i
    a.o -> b11.i
    b11.o -> a.i
    a.o -> b10.i
    b10.o -> a.i
    b5.o -> a.i
    a.o -> b3.i
    a.o -> b1.i
    b1.o -> a.i
    a.o -> b4.i
    b4.o -> a.i
    a.o -> b15.i
    b15.o -> a.i
    b2.o -> a.i
    a.o -> b9.i
    b9.o -> a.i
    a.o -> b16.i
    b13.o -> a.i
    b6.o -> a.i
    b7.o -> a.i
  }
}
