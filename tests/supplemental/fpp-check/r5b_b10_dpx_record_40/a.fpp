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
 product record R0: U32 id 0x182000
 product record R1: U32 id 0x349000
 product record R2: U32 id 0x220000
 product record R3: U32 id 0x3d6000
 product record R4: U32 id 0xb7000
 product record R5: U32 id 0x282000
 product record R6: U32 id 0x3bf000
 product record R7: U32 id 0x1ff000
 product record R8: U32 id 0x378000
 product record R9: U32 id 0x15a000
 product record R10: U32 id 0xb8000
 product record R11: U32 id 0x5b000
 product record R12: U32 id 0x1f7000
 product record R13: U32 id 0x116000
 product record R14: U32 id 0x20f000
 product record R15: U32 id 0x320000
 product record R16: U32 id 0x231000
 product record R17: U32 id 0x202000
 product record R18: U32 id 0x171000
 product record R19: U32 id 0x40000
 product record R20: U32 id 0x324000
 product record R21: U32 id 0x32e000
 product record R22: U32 id 0x319000
 product record R23: U32 id 0x16c000
 product record R24: U32 id 0x2c7000
 product record R25: U32 id 0x259000
 product record R26: U32 id 0x2a7000
 product record R27: U32 id 0x23000
 product record R28: U32 id 0x309000
 product record R29: U32 id 0x139000
 product record R30: U32 id 0x174000
 product record R31: U32 id 0x23c000
 product record R32: U32 id 0x2d1000
 product record R33: U32 id 0x2ac000
 product record R34: U32 id 0x11f000
 product record R35: U32 id 0x357000
 product record R36: U32 id 0x1f1000
 product record R37: U32 id 0x10f000
 product record R38: U32 id 0x314000
 product record R39: U32 id 0x2c3000
}
