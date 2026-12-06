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
constant a = [ { mAaBBBB = 1.5, mAaAaBB = 1.5, mBBAaBB = 2, mAaAaAa = 1, mBBAaAa = 1, mAaBBAa = 2 }, { mAaBBAa = 1.5, mAaBBBB = 1, mAaAaAa = 1, q8 = 1.5, q7 = 1.5, q6 = 1, q3 = 1.5, q5 = 1, q4 = 2, q1 = 1.5, q2 = 2, q0 = 1.5 }, { rAaAaBB = 1, rAaBBAa = 1, rAaBBBB = 1, rBBAaAa = 1, rAaAaAa = 1, mAaBBAa = 1.5, mAaBBBB = 1 } ]
struct S { x: U32 } default { x = a[0].mAaBBBB }
constant b = a[1].mAaBBAa + true
