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
 product container R0 id 93845
 product container R1 id 38515
 product container R2 id 44574
 product container R3 id 85156
 product container R4 id 23415
 product container R5 id 76108
 product container R6 id 1517
 product container R7 id 62167
 product container R8 id 71695
 product container R9 id 32858
 product container R10 id 42717
 product container R11 id 88033
 product container R12 id 35872
 product container R13 id 60678
 product container R14 id 37857
 product container R15 id 65581
 product container R16 id 84860
 product container R17 id 88295
 product container R18 id 46736
 product container R19 id 45597
 product container R20 id 35897
 product container R21 id 84418
 product container R22 id 45296
 product container R23 id 96708
 product container R24 id 53538
 product container R25 id 45881
 product container R26 id 22606
 product container R27 id 90221
 product container R28 id 58954
 product container R29 id 47746
 product container R30 id 43822
 product container R31 id 67913
 product container R32 id 18593
 product container R33 id 69381
 product container R34 id 21780
 product container R35 id 26037
 product container R36 id 47451
 product container R37 id 62552
 product container R38 id 37074
 product container R39 id 90626
}
