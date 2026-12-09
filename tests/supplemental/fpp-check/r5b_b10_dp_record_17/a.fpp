type FwSizeStoreType = U16
constant FW_FIXED_LENGTH_STRING_SIZE = 16
module Fw { port Time
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet
 port TimeGet
 port BufferSend }
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U64
passive component C {
 product request port pr
 product send port ps
 time get port tg
 sync product recv port prr
 product record R0: U32 id 1189
 product record R1: U32 id 59352
 product record R2: U32 id 6124
 product record R3: U32 id 92767
 product record R4: U32 id 23713
 product record R5: U32 id 81751
 product record R6: U32 id 25758
 product record R7: U32 id 15600
 product record R8: U32 id 99055
 product record R9: U32 id 32255
 product record R10: U32 id 60582
 product record R11: U32 id 45138
 product record R12: U32 id 67173
 product record R13: U32 id 46503
 product record R14: U32 id 68773
 product record R15: U32 id 32885
 product record R16: U32 id 60666
}
