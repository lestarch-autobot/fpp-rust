module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Log
 port LogText
 port Tlm
 port Time
 port PrmGet
 port PrmSet
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet }
type FwSizeStoreType = U16
type FwEnumStoreType = I32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U32
type FwTlmPacketizeIdType = U16
type FwIndexType = I32
type FwQueuePriorityType = U32
type FwTaskPriorityType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
#UNCONN
port P
passive component A {
  output port p_Whz_C7W: P
  sync input port p_U: [5] P
}
instance a0: A base id 0x100
topology T0 { instance a0 }
instance a1: A base id 0x200
topology T2 { instance a1 }
instance a2: A base id 0x300
topology T6 { instance a2 }
instance a3: A base id 0x400
topology T1 { instance a3 }
instance a4: A base id 0x500
topology T4 { instance a4 }
instance a5: A base id 0x600
topology T5 { instance a5 }
instance a6: A base id 0x700
topology T3 { instance a6 }
instance a7: A base id 0x800
topology T8 { instance a7 }
instance a8: A base id 0x900
topology T7 { instance a8 }
