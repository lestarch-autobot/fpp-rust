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
  output port o: [7] P
  sync input port i: [7] P
  match o with i
}
passive component B { sync input port i: P
 output port o: P }
instance a: A base id 0x100
instance b__2O: B base id 0x1000
instance b_H3WLhMLrLV: B base id 0x1100
instance b_GgGM21b: B base id 0x1200
instance b_WA: B base id 0x1300
instance b_WvRpFyR: B base id 0x1400
topology T {
  instance a
  instance b__2O
  instance b_H3WLhMLrLV
  instance b_GgGM21b
  instance b_WA
  instance b_WvRpFyR
  connections G {
    b__2O.o -> a.i
    b_H3WLhMLrLV.o -> a.i
    a.o -> b_GgGM21b.i
    b_GgGM21b.o -> a.i
    a.o -> b_WA.i
    a.o -> b_WvRpFyR.i
  }
}
