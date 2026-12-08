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
 product container R0 id 0x50000
 product container R1 id 0x2e0000
 product container R2 id 0x2ae000
 product container R3 id 0x2eb000
 product container R4 id 0x1aa000
 product container R5 id 0xaf000
 product container R6 id 0x277000
 product container R7 id 0x31f000
 product container R8 id 0x3be000
 product container R9 id 0x252000
 product container R10 id 0x210000
 product container R11 id 0x2a9000
 product container R12 id 0x1ae000
 product container R13 id 0x135000
 product container R14 id 0x27e000
 product container R15 id 0x236000
 product container R16 id 0x319000
 product container R17 id 0x377000
 product container R18 id 0x28c000
 product container R19 id 0x115000
 product container R20 id 0x2e1000
 product container R21 id 0x1c000
 product container R22 id 0xc8000
 product container R23 id 0xa3000
 product container R24 id 0x258000
 product container R25 id 0x1c3000
 product container R26 id 0x27f000
 product container R27 id 0x299000
 product container R28 id 0xb9000
 product container R29 id 0xe0000
 product container R30 id 0x309000
 product container R31 id 0x2be000
 product container R32 id 0xb8000
 product container R33 id 0x286000
 product container R34 id 0x2df000
 product container R35 id 0x2a000
 product container R36 id 0x1e2000
 product container R37 id 0xe7000
 product container R38 id 0xa9000
 product container R39 id 0x37000
}
