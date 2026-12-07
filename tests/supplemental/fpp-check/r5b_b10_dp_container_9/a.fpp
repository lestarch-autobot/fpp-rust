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
 product container R0 id 63074
 product container R1 id 61936
 product container R2 id 92362
 product container R3 id 23084
 product container R4 id 7471
 product container R5 id 33578
 product container R6 id 2997
 product container R7 id 98277
 product container R8 id 46877
}
