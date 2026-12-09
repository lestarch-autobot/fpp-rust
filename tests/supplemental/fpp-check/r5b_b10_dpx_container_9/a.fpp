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
 product container R0 id 0x361000
 product container R1 id 0x19d000
 product container R2 id 0x12000
 product container R3 id 0x232000
 product container R4 id 0x326000
 product container R5 id 0x1ac000
 product container R6 id 0x176000
 product container R7 id 0x181000
 product container R8 id 0x250000
}
