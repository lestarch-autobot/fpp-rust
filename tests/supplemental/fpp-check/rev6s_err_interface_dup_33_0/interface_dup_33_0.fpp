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
  sync input port pAaAaBBAaAaBB: P
  sync input port pAaAaAaAaBBAa: P
  sync input port pAaAaBBBBAaBB: P
  sync input port pAaBBAaBBAaBB: P
  sync input port pAaBBBBAaAaBB: P
  sync input port pAaAaAaBBAaAa: P
  sync input port pAaBBAaAaAaBB: P
  sync input port pAaBBAaAaBBAa: P
  sync input port pAaAaAaBBBBAa: P
  sync input port pAaAaBBAaBBBB: P
  sync input port pAaBBBBBBAaAa: P
  sync input port pAaAaAaAaBBBB: P
  sync input port pAaBBAaBBAaAa: P
  sync input port pAaBBAaBBBBAa: P
  sync input port pAaBBBBAaAaAa: P
  sync input port pAaBBBBBBBBBB: P
  sync input port pAaAaBBBBAaAa: P
  sync input port pAaAaBBBBBBBB: P
  sync input port pAaBBAaAaBBBB: P
  sync input port pAaAaBBAaAaAa: P
  sync input port pAaAaAaAaAaBB: P
  sync input port pAaAaAaBBBBBB: P
  sync input port pAaBBBBAaBBAa: P
  sync input port pAaAaBBAaBBAa: P
  sync input port pAaBBBBBBAaBB: P
  sync input port pAaBBBBAaBBBB: P
  sync input port pAaAaAaAaAaAa: P
  sync input port pBBAaAaAaAaAa: P
  sync input port pAaAaAaBBAaBB: P
  sync input port pAaAaBBBBBBAa: P
  sync input port pAaBBAaAaAaAa: P
  sync input port pAaBBAaBBBBBB: P
  sync input port pAaBBBBBBBBAa: P
}
interface J {
  sync input port pAaAaAaAaBBBB: P
  sync input port pAaBBAaAaBBBB: P
  sync input port pAaBBAaAaAaAa: Q
  sync input port pAaAaAaAaAaAa: P
  sync input port pAaAaBBBBBBAa: P
  sync input port pAaAaAaBBBBBB: Q
  sync input port pAaBBAaBBAaBB: Q
  sync input port pAaBBBBAaBBAa: Q
  sync input port pAaAaBBBBAaBB: P
  sync input port pAaBBAaBBBBBB: P
  sync input port pAaBBBBAaBBBB: P
  sync input port pAaBBBBAaAaBB: P
  sync input port pAaBBAaBBAaAa: Q
  sync input port pAaBBAaBBBBAa: Q
  sync input port pBBAaAaAaAaAa: Q
  sync input port pAaBBBBAaAaAa: Q
}
passive component C {
  import I
  import J
}
