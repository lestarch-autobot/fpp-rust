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
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port logOut
  text event port logTextOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  product send port dpSend
  product request port dpReq
  sync product recv port dpRecv
  product get port dpGet
  product record RAaBBAaBB: U32 id 0x80000002
  product record RAaAaAaAa: U32 id 0x80000001
  product record RAaAaBBBB: U32 id 0x7ffffffc
  product record RBBAaAaAa: U32 id 0x7ffffffd
  product record RAaAaBBAa: U32 id 0x7ffffffe
  product record RAaBBBBBB: U32 id 0x80000000
  product record RAaBBAaAa: U32 id 0x7fffffff
  product record RAaBBBBAa: U32 id 0x80000003
  product record RAaAaAaBB: U32 id 0x80000004
}
