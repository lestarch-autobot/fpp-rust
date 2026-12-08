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
 product container R0 id 0x1a8000
 product container R1 id 0xa9000
 product container R2 id 0x3be000
 product container R3 id 0x95000
 product container R4 id 0x10e000
 product container R5 id 0x42000
}
