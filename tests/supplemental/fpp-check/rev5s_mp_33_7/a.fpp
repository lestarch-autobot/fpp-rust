module Fw {
  port Cmd(opCode: FwOpcodeType, cmdSeq: U32, ref args: U32)
  port CmdReg(opCode: FwOpcodeType)
  port CmdResponse(opCode: FwOpcodeType, cmdSeq: U32, response: U32)
  port Log(a: FwEventIdType)
  port LogText(a: FwEventIdType)
  port Time(ref t: U32)
  port Tlm(a: FwChanIdType)
  port PrmGet(a: FwPrmIdType) -> U32
  port PrmSet(a: FwPrmIdType)
  port DpRequest(a: U32)
  port DpResponse(a: U32)
  port DpSend(a: U32)
  port DpGet(a: U32) -> U32
}
module Svc { port Ping(key: U32) }
type FwOpcodeType = U32
type FwEventIdType = U32
type FwChanIdType = U32
type FwPrmIdType = U32
type FwSizeType = U64
type FwSizeStoreType = U16
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwPacketDescriptorType = U16
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwTlmPacketizeIdType = U16
type FwQueuePriorityType = U8
type FwSignedSizeType = I64
type FwAssertArgType = I32
type FwIndexType = I16
type FwTaskPriorityType = U8
type FwTraceIdType = U32
type FwEnumStoreType = I32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
port P(x: U32)
passive component A {
  sync input port pin: [36] P
  output port pout: [36] P
  match pout with pin
}
passive component B {
  sync input port pin: [2] P
  output port pout: [2] P
}
instance a: A base id 0x100
instance i0: B base id 4096
instance i1: B base id 4352
instance i2: B base id 4608
instance i3: B base id 4864
instance i4: B base id 5120
instance i5: B base id 5376
instance i6: B base id 5632
instance i7: B base id 5888
instance i8: B base id 6144
instance i9: B base id 6400
instance i10: B base id 6656
instance i11: B base id 6912
instance i12: B base id 7168
instance i13: B base id 7424
instance i14: B base id 7680
instance i15: B base id 7936
instance i16: B base id 8192
instance i17: B base id 8448
instance i18: B base id 8704
instance i19: B base id 8960
instance i20: B base id 9216
instance i21: B base id 9472
instance i22: B base id 9728
instance i23: B base id 9984
instance i24: B base id 10240
instance i25: B base id 10496
instance i26: B base id 10752
instance i27: B base id 11008
instance i28: B base id 11264
instance i29: B base id 11520
instance i30: B base id 11776
instance i31: B base id 12032
instance i32: B base id 12288
