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
  sync input port pin: [73] P
  output port pout: [73] P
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
instance i33: B base id 12544
instance i34: B base id 12800
instance i35: B base id 13056
instance i36: B base id 13312
instance i37: B base id 13568
instance i38: B base id 13824
instance i39: B base id 14080
instance i40: B base id 14336
instance i41: B base id 14592
instance i42: B base id 14848
instance i43: B base id 15104
instance i44: B base id 15360
instance i45: B base id 15616
instance i46: B base id 15872
instance i47: B base id 16128
instance i48: B base id 16384
instance i49: B base id 16640
instance i50: B base id 16896
instance i51: B base id 17152
instance i52: B base id 17408
instance i53: B base id 17664
instance i54: B base id 17920
instance i55: B base id 18176
instance i56: B base id 18432
instance i57: B base id 18688
instance i58: B base id 18944
instance i59: B base id 19200
instance i60: B base id 19456
instance i61: B base id 19712
instance i62: B base id 19968
instance i63: B base id 20224
instance i64: B base id 20480
instance i65: B base id 20736
instance i66: B base id 20992
instance i67: B base id 21248
instance i68: B base id 21504
instance i69: B base id 21760
