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
passive component C {
  async input port pBBBBBB: P
  sync input port pAaBBAa: P
  async input port pAaBBBB: P
  async input port p4: P
  async input port p3: P
  async input port p2: P
  async input port p6: P
  async input port p7: P
  sync input port pBBBBAa: P
  sync input port pBBAaBB: P
  sync input port pBBAaAa: P
  sync input port pAaAaAa: P
  async input port pAaAaBB: P
  sync input port p8: P
  async input port p5: P
  async input port p1: P
  async input port p0: P
}
