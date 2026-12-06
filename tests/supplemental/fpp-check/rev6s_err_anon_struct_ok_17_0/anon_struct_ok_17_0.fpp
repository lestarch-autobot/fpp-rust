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
constant a = [ { m4 = 1, m2 = 1.5, m1 = 1.5, m6 = 1.5, mBBBBBB = 1.5, m7 = 1.5, mAaAaBB = 1, m5 = 2, m0 = 1.5, mBBAaBB = 2, m3 = 1.5, mBBBBAa = 1.5, m8 = 2, mAaAaAa = 1.5, mAaBBAa = 1.5, mBBAaAa = 1, mAaBBBB = 1 }, { mBBAaAa = 1.5, m3 = 1.5, m2 = 1.5, m7 = 1.5, mAaBBAa = 1.5, mAaAaAa = 1.5, q_7N = 2 }, { r_5 = 1.5, r_dPkKijWX6 = 1, r_nKLhubMwFoi = 1.5, r_1 = 2, r_OrXZrGoKwsKi = 1.5, mBBAaAa = 1.5, m3 = 1.5 } ]
struct S { x: U32 } default { x = a[0].m4 }
array A = [2] U32 default a
