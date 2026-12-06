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
  product container K3 id 0x33
  product container K11 id 0xd
  product container K4 id 0x46
  product container K12 id 0x2f
  product container K14 id 0x37
  product container K15 id 0x42
  product container K5 id 0x1a
  product container K16 id 0x41
  product container K6 id 0x10
  product container K13 id 0x47
  product container K9 id 0x39
  product container K8 id 0x38
  product container K7 id 0x24
  product container K1 id 0x4
  product container K2 id 0x25
  product container K10 id 0x3e
  product container K0 id 0x36
}
