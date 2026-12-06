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
  telemetry ChAaAaAa: U32 id 0x200000000
  telemetry ChBBAaBB: U32 id 0x100000003
  telemetry ChAaBBBB: U32 id 0x100000080
  telemetry ChAaAaBB: U32 id 0x10040
  telemetry ChAaBBAa: U32 id 0x200000001
  telemetry ChBBAaAa: U32 id 0x11400
}
instance c: C base id 0x100
instance d: C base id 0x10000000000
topology T {
  instance c
  instance d
  telemetry packets P {
    packet A id 0 group 0 { c.ChAaAaAa }
  }
}
