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
 product record R0: U32 id 85323
 product record R1: U32 id 55280
 product record R2: U32 id 19087
 product record R3: U32 id 7301
 product record R4: U32 id 83666
 product record R5: U32 id 4288
 product record R6: U32 id 64692
 product record R7: U32 id 43802
 product record R8: U32 id 27139
 product record R9: U32 id 17114
 product record R10: U32 id 95900
 product record R11: U32 id 73930
 product record R12: U32 id 17403
 product record R13: U32 id 82627
 product record R14: U32 id 54240
 product record R15: U32 id 13976
 product record R16: U32 id 22127
 product record R17: U32 id 56958
 product record R18: U32 id 48889
 product record R19: U32 id 19561
 product record R20: U32 id 7703
 product record R21: U32 id 55134
 product record R22: U32 id 38641
 product record R23: U32 id 18507
 product record R24: U32 id 59395
 product record R25: U32 id 81317
 product record R26: U32 id 22189
 product record R27: U32 id 68445
 product record R28: U32 id 59446
 product record R29: U32 id 63983
 product record R30: U32 id 90287
 product record R31: U32 id 95617
 product record R32: U32 id 41641
 product record R33: U32 id 62789
 product record R34: U32 id 35918
 product record R35: U32 id 38144
 product record R36: U32 id 61614
 product record R37: U32 id 52925
 product record R38: U32 id 19202
 product record R39: U32 id 14753
}
