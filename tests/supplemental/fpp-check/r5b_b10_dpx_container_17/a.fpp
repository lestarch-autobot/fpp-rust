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
 product container R0 id 0x1ef000
 product container R1 id 0xa5000
 product container R2 id 0x2e1000
 product container R3 id 0x31000
 product container R4 id 0x52000
 product container R5 id 0x267000
 product container R6 id 0x222000
 product container R7 id 0x3b1000
 product container R8 id 0x19f000
 product container R9 id 0x20000
 product container R10 id 0xf3000
 product container R11 id 0x2f6000
 product container R12 id 0x260000
 product container R13 id 0x160000
 product container R14 id 0x34e000
 product container R15 id 0x100000
 product container R16 id 0x1d2000
}
