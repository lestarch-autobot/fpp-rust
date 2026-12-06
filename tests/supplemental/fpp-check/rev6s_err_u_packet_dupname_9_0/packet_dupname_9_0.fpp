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
  telemetry X: U32
}
instance c: C base id 0x100
topology T {
  instance c
  telemetry packets P {
    packet PkBBBB id 0 group 0 { c.X }
    packet PkAaAa id 1 group 1 { c.X }
    packet PkBBBB id 2 group 2 { c.X }
    packet PkBBBB id 0x60 group 0 { c.X }
    packet PkAaAa id 4 group 1 { c.X }
    packet PkAaBB id 5 group 2 { c.X }
    packet PkBBBB id 0x2000 group 0 { c.X }
    packet PkBBBB id 7 group 1 { c.X }
    packet PkBBBB id 0x20 group 2 { c.X }
  }
}
