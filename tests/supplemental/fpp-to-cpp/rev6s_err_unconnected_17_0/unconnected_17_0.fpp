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
  output port pAaBBAa: P
  output port pBBAaBB: [2] P
  sync input port pAaAaBB: [5] P
  sync input port p4: P
  output port p5: P
  sync input port p1: P
  output port pBBBBBB: [5] P
  output port p6: [2] P
  output port pAaBBBB: [5] P
  sync input port p7: [5] P
  output port p0: [2] P
  output port pBBBBAa: [2] P
  sync input port p2: [5] P
  sync input port p3: [2] P
  sync input port pBBAaAa: [2] P
  output port pAaAaAa: P
  output port p8: [5] P
}
instance a0: A base id 0x100
topology T_nMneh_cQ { instance a0 }
instance a1: A base id 0x200
topology T_cvEyY0ffO { instance a1 }
instance a2: A base id 0x300
topology T_DBS { instance a2 }
instance a3: A base id 0x400
topology T_qYZsr { instance a3 }
instance a4: A base id 0x500
topology T_6 { instance a4 }
