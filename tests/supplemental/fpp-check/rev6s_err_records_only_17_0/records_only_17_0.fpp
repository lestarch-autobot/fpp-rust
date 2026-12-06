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
  product record R2: U32 id 0x31
  product record R15: U32 id 0x17
  product record R9: U32 id 0x33
  product record R4: U32 id 0x10
  product record R10: U32 id 0xa
  product record R13: U32 id 0x1a
  product record R16: U32 id 0x27
  product record R8: U32 id 0x15
  product record R14: U32 id 0x1b
  product record R6: U32 id 0x35
  product record R12: U32 id 0x2f
  product record R3: U32 id 0x20
  product record R7: U32 id 0x2c
  product record R11: U32 id 0x30
  product record R1: U32 id 0x46
  product record R0: U32 id 0x3f
  product record R5: U32 id 0x3a
}
