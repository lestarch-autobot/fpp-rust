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
state machine M
passive component C {
  state machine instance mAaBBAaBBBB: M
  state machine instance mBBAaAaAaAa: M
  state machine instance mAaBBBBAaBB: M
  state machine instance mAaBBAaBBAa: M
  state machine instance mAaAaBBAaAa: M
  state machine instance mAaBBBBAaAa: M
  state machine instance mAaBBAaAaAa: M
  state machine instance mAaAaAaBBBB: M
  state machine instance mAaBBAaAaBB: M
  state machine instance mAaAaAaBBAa: M
  state machine instance mAaAaAaAaAa: M
  state machine instance mAaAaBBAaBB: M
  state machine instance mAaAaBBBBBB: M
  state machine instance mAaAaBBBBAa: M
  state machine instance mAaBBBBBBAa: M
  state machine instance mAaAaAaAaBB: M
  state machine instance mAaBBBBBBBB: M
}
