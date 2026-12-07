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
 product container R0 id 19424
 product container R1 id 44559
 product container R2 id 36133
 product container R3 id 92092
 product container R4 id 71453
 product container R5 id 12068
 product container R6 id 40953
 product container R7 id 89910
 product container R8 id 41523
 product container R9 id 40130
 product container R10 id 23262
 product container R11 id 10249
 product container R12 id 82156
 product container R13 id 19512
 product container R14 id 94520
 product container R15 id 90331
 product container R16 id 40541
}
