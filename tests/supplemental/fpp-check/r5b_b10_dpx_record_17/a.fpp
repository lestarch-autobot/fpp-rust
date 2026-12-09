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
 product record R0: U32 id 0x6e000
 product record R1: U32 id 0x25b000
 product record R2: U32 id 0x2fe000
 product record R3: U32 id 0x31f000
 product record R4: U32 id 0x330000
 product record R5: U32 id 0x178000
 product record R6: U32 id 0x370000
 product record R7: U32 id 0x12e000
 product record R8: U32 id 0x25000
 product record R9: U32 id 0x1bb000
 product record R10: U32 id 0x3c8000
 product record R11: U32 id 0x5d000
 product record R12: U32 id 0xd5000
 product record R13: U32 id 0x15c000
 product record R14: U32 id 0x20d000
 product record R15: U32 id 0x271000
 product record R16: U32 id 0x173000
}
