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
  output port o: [6] P
  sync input port i: [6] P
  match o with i
}
passive component B { sync input port i: P
 output port o: P }
instance a: A base id 0x100
instance b1: B base id 0x1000
instance bAa: B base id 0x1100
instance bBB: B base id 0x1200
instance b0: B base id 0x1300
topology T {
  instance a
  instance b1
  instance bAa
  instance bBB
  instance b0
  connections G {
    a.o -> b1.i
    b1.o -> a.i
    a.o -> bAa.i
    bAa.o -> a.i
    a.o -> bBB.i
    bBB.o -> a.i
    a.o -> b0.i
    b0.o -> a.i
  }
}
