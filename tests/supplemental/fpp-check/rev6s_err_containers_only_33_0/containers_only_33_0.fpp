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
  product container K_8Wx id 0x7ffffffb
  product container K_D id 0x8000000c
  product container K_4uhvZLlS id 0x8000000e
  product container K_RTdhV id 0x8000000b
  product container K_uMYgP4zj id 0x80000005
  product container K__R_9v0 id 0x7ffffff2
  product container K_9SARI1H id 0x80000004
  product container K_WxIzbNahYx id 0x7ffffff6
  product container K_EAg1z3Do77v id 0x7ffffff7
  product container K_H9Y2uA0 id 0x80000008
  product container K_M id 0x80000001
  product container K_0czXwRv id 0x7ffffff8
  product container K_8Ov0 id 0x7ffffff3
  product container K_GkDGnstB0vr id 0x7ffffffe
  product container K_0lQqqjRClWx id 0x80000009
  product container K_nbbxVE id 0x7ffffffd
  product container K_0_6qgxV id 0x8000000f
  product container K_xZcY0sXpq_ id 0x7ffffff0
  product container K_0feSSkg id 0x8000000a
  product container K_75IFE id 0x7ffffffc
  product container K_UpUcf27wto id 0x80000006
  product container K_nFnfEx id 0x7ffffff5
  product container K_0HUemdB6 id 0x80000003
  product container K_TW20YrP id 0x80000002
  product container K_0xDjmFX id 0x7ffffff4
  product container K_hy4xK5lMpNQ id 0x7ffffffa
  product container K_Eh3YtfevdFJ id 0x8000000d
  product container K_sMy id 0x80000000
  product container K_0rW6LHHuq id 0x80000007
  product container K_8U id 0x80000010
  product container K_5smL9 id 0x7ffffff1
  product container K_13MpuYn id 0x7ffffff9
  product container K_8L1Dcv id 0x7fffffff
}
