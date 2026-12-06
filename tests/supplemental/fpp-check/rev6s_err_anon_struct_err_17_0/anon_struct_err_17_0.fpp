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
enum E { X, Y }
constant a = [ { mAaBBBB = "s", m7 = true, mBBBBAa = E.X, mBBBBBB = 1.5, m4 = E.X, m1 = E.X, m3 = 1, mAaBBAa = true, mAaAaBB = E.X, m5 = {a=1}, mBBAaAa = {a=1}, m6 = 1.5, m2 = 1.5, m8 = E.X, mAaAaAa = [1,2], mBBAaBB = "s", m0 = {a=1} }, { mAaAaBB = {a=1}, m8 = {a=1}, m2 = [1,2], mBBBBBB = 1, m4 = E.X, m7 = 1, m5 = "s", mBBAaBB = E.X, q4 = 1.5, q3 = 1.5, q1 = "s", q2 = "s", q0 = "s" } ]
