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
  telemetry Y: U32 id 16
}
instance i5: C base id 0x100000900
instance i15: C base id 0x100000400
instance iAaBBBBAa: C base id 0x100000000
instance iAaAaAaBB: C base id 0x100000300
instance iAaAaBBBB: C base id 0x100000600
instance i10: C base id 0x100000300
instance iBBBBBBAa: C base id 0x100000010
instance i1: C base id 0x100000000
instance iBBBBAaAa: C base id 0x100000600
instance i2: C base id 0x100000900
instance iAaAaBBAa: C base id 0x100000010
instance iBBAaBBAa: C base id 0x100000020
instance i8: C base id 0x100000000
instance i13: C base id 0x100000000
instance iAaBBAaAa: C base id 0x100000000
instance i12: C base id 0x100000000
instance iBBBBBBBB: C base id 0x100000030
instance i6: C base id 0x100000000
instance iAaAaAaAa: C base id 0x100000200
instance i4: C base id 0x100000000
instance iAaBBBBBB: C base id 0x100000000
instance i11: C base id 0x100000000
instance iBBAaAaBB: C base id 0x100000000
instance i9: C base id 0x100000000
instance i16: C base id 0x100000200
instance i14: C base id 0x100000300
instance iBBAaBBBB: C base id 0x100000000
instance iAaBBAaBB: C base id 0x100000000
instance i7: C base id 0x100000030
instance iBBBBAaBB: C base id 0x100000000
instance i3: C base id 0x100000002
instance i0: C base id 0x100000002
instance iBBAaAaAa: C base id 0x100000000
