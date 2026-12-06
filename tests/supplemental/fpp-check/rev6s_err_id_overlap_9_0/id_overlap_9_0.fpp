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
  telemetry X: U32 id 0
  telemetry Y: U32 id 1
}
instance iAaBBBBBB: C base id 0x200
instance iBBAaAaAa: C base id 0x300
instance iAaAaBBAa: C base id 0x100
instance iAaAaAaBB: C base id 0x500
instance iAaBBAaBB: C base id 0x300
instance iAaBBAaAa: C base id 0x100
instance iAaAaBBBB: C base id 0x700
instance iAaAaAaAa: C base id 0x100
instance iAaBBBBAa: C base id 0x700
