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
  output port o: [8] P
  sync input port i: [8] P
  match o with i
}
passive component B { sync input port i: P
 output port o: P }
instance a: A base id 0x100
instance bBBAa: B base id 0x1000
instance b2: B base id 0x1100
instance bAaBB: B base id 0x1200
instance bAaAa: B base id 0x1300
instance b0: B base id 0x1400
instance b1: B base id 0x1500
topology T {
  instance a
  instance bBBAa
  instance b2
  instance bAaBB
  instance bAaAa
  instance b0
  instance b1
  connections G {
    a.o -> bBBAa.i
    bBBAa.o -> a.i
    a.o -> b2.i
    a.o -> bAaBB.i
    a.o -> bAaAa.i
    a.o -> b0.i
    a.o -> b1.i
    b1.o -> a.i
  }
}
