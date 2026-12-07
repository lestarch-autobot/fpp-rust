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
 product record R0: U32 id 0x43000
 product record R1: U32 id 0x13d000
 product record R2: U32 id 0x16b000
 product record R3: U32 id 0x346000
 product record R4: U32 id 0x139000
 product record R5: U32 id 0x1ec000
 product record R6: U32 id 0x2c9000
 product record R7: U32 id 0x143000
 product record R8: U32 id 0xbd000
}
