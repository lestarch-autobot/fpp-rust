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
port P
port Q
interface I {
  sync input port pAaBBBBAaBB: P
  sync input port pAaBBAaBBBB: P
  sync input port pAaAaAaBBAa: P
  sync input port pAaAaAaAaBB: P
  sync input port pAaBBAaAaAa: P
  sync input port pAaAaAaBBBB: P
  sync input port pAaAaBBBBAa: P
  sync input port pAaBBAaBBAa: P
  sync input port pBBAaAaAaAa: P
  sync input port pAaBBBBBBBB: P
  sync input port pAaBBBBAaAa: P
  sync input port pAaBBAaAaBB: P
  sync input port pAaAaAaAaAa: P
  sync input port pAaAaBBAaBB: P
  sync input port pAaAaBBAaAa: P
  sync input port pAaBBBBBBAa: P
  sync input port pAaAaBBBBBB: P
}
interface J {
  sync input port pAaBBBBAaBB: P
  sync input port pAaAaBBBBBB: Q
  sync input port pAaBBBBBBAa: Q
  sync input port pAaAaAaBBBB: P
  sync input port pAaAaBBAaBB: P
  sync input port pAaBBAaAaBB: Q
  sync input port pAaAaAaAaBB: P
  sync input port pAaAaBBAaAa: Q
}
passive component C {
  import I
  import J
}
