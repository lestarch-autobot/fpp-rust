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
constant a = [ { m8 = 1.5, m19 = 1.5, m24 = 1, m5 = 1.5, m16 = 1, m31 = 2, m32 = 1, m6 = 2, m12 = 2, m20 = 1, m23 = 1, m22 = 1.5, m17 = 1.5, m13 = 2, m27 = 1, m11 = 2, m0 = 2, m10 = 1.5, m15 = 2, m25 = 1, m2 = 2, m30 = 1, m3 = 1, m14 = 2, m9 = 2, m26 = 1.5, m29 = 1, m18 = 1, m28 = 1.5, m4 = 1.5, m21 = 1.5, m7 = 1.5, m1 = 1.5 }, { m16 = 1, m12 = 1.5, m6 = 1, m25 = 1, m13 = 1, m3 = 1, m27 = 2, q0 = 1.5 }, { rAa = 1.5, r1 = 1, rBB = 2, r2 = 1, r0 = 2, m16 = 1.5, m12 = 1.5 } ]
struct S { x: U32 } default { x = a[0].m8 }
array A = [2] U32 default a
