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
constant a = [ { mBB = 1.5, m2 = 1.5, m1 = 2, m0 = 1, mAa = 1 }, { m1 = 1, mBB = 2, mAa = 1, m0 = 1, m2 = 1.5, q_1T = 1 }, { r0 = 2, m1 = 1, mBB = 1.5 } ]
struct S { x: U32 } default { x = a[0].mBB }
array A = [2] U32 default a
