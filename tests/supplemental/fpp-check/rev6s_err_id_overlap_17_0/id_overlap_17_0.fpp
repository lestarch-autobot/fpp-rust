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
instance i_8XOESdJN: C base id 0x100
instance i_QGFgKnQ8lX: C base id 0x100
instance i_l3UzvoUeR_8: C base id 0x101
instance i_HnNWwD0b: C base id 0x100
instance i_i: C base id 0x100
instance i_pYUJFF5n: C base id 0x100
instance i_ncPhb: C base id 0xa00
instance i_Tc4PEJt0: C base id 0x120
instance i_0: C base id 0x120
instance i__bP6V: C base id 0x100
instance i_8kA0hr: C base id 0x102
instance i_mSC0: C base id 0x110
instance i_OFmPRBAyw: C base id 0x500
instance i_7OsFYb: C base id 0x100
instance i_5w0wB89U51ye: C base id 0x700
instance i_ebHGv7lVVg: C base id 0x100
instance i_v5pu: C base id 0x100
