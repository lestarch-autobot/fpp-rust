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
#UNCONN
port P
passive component A {
  output port pAaBB: [2] P
  output port pAaAa: P
  sync input port p3: [5] P
  sync input port p0: [5] P
  output port pBBAa: [5] P
  sync input port p2: P
  output port pBBBB: [5] P
  sync input port p4: [2] P
  sync input port p1: [2] P
}
instance a0: A base id 0x100
topology T0 { instance a0 }
instance a1: A base id 0x200
topology T1 { instance a1 }
