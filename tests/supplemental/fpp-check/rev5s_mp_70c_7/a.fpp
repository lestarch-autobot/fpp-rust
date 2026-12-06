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
instance i18: B base id 4096
instance i38: B base id 4352
instance i37: B base id 4608
instance i24: B base id 4864
instance i6: B base id 5120
instance i32: B base id 5376
instance i61: B base id 5632
instance i43: B base id 5888
instance i63: B base id 6144
instance i51: B base id 6400
instance i39: B base id 6656
instance BBAa: B base id 6912
instance AaBBAa: B base id 7168
instance i26: B base id 7424
instance i31: B base id 7680
instance i72: B base id 7936
instance i66: B base id 8192
instance i55: B base id 8448
instance i22: B base id 8704
instance AaAaBB: B base id 8960
instance i5: B base id 9216
instance i73: B base id 9472
instance AaBB: B base id 9728
instance i29: B base id 9984
instance i65: B base id 10240
instance i54: B base id 10496
instance i7: B base id 10752
instance i30: B base id 11008
instance i52: B base id 11264
instance i71: B base id 11520
instance i59: B base id 11776
instance i74: B base id 12032
instance i28: B base id 12288
instance i67: B base id 12544
instance i48: B base id 12800
instance i14: B base id 13056
instance BBAaBB: B base id 13312
instance i3: B base id 13568
instance i49: B base id 13824
instance i36: B base id 14080
instance i41: B base id 14336
instance i8: B base id 14592
instance i35: B base id 14848
instance i15: B base id 15104
instance i19: B base id 15360
instance i46: B base id 15616
instance i64: B base id 15872
instance i58: B base id 16128
instance i44: B base id 16384
instance i20: B base id 16640
instance BBAaAa: B base id 16896
instance i2: B base id 17152
instance i34: B base id 17408
instance i10: B base id 17664
instance i68: B base id 17920
instance i0: B base id 18176
instance i33: B base id 18432
instance i50: B base id 18688
instance i13: B base id 18944
instance AaAaAa: B base id 19200
instance i62: B base id 19456
instance i40: B base id 19712
instance i21: B base id 19968
instance BBBBAa: B base id 20224
instance i56: B base id 20480
instance i12: B base id 20736
instance BBBB: B base id 20992
instance i57: B base id 21248
instance i70: B base id 21504
instance i53: B base id 21760
topology T {
  instance a
  instance i67
  instance i66
  instance i21
  instance i36
  instance AaBBAa
  instance i37
  instance i43
  instance i52
  instance i61
  instance i39
  instance i5
  instance i59
  instance i3
  instance i20
  instance i73
  instance AaAaBB
  instance i63
  instance i74
  instance i56
  instance i44
  instance i32
  instance i30
  instance i15
  instance i7
  instance i54
  instance i49
  instance i34
  instance i53
  instance i58
  instance i41
  instance i29
  instance i33
  instance i19
  instance AaBB
  instance i72
  instance i18
  instance i70
  instance i35
  instance i40
  instance BBAaAa
  instance i46
  instance BBBB
  instance i2
  instance BBAa
  instance i38
  instance i48
  instance i64
  instance i26
  instance i0
  instance i24
  instance i13
  instance i50
  instance i31
  instance i10
  instance i28
  instance i68
  instance i51
  instance AaAaAa
  instance i22
  instance i62
  instance i6
  instance i14
  instance i8
  instance i57
  instance i12
  instance i55
  instance i65
  instance BBAaBB
  instance i71
  instance BBBBAa
  connections G0 {
    a.pout[15] -> i19.pin
    i41.pout -> a.pin
    i34.pout -> a.pin
    a.pout[70] -> i52.pin
    a.pout[18] -> i20.pin
    i40.pout -> a.pin[49]
    a.pout[13] -> i56.pin
    a.pout -> i7.pin
    a.pout[67] -> i62.pin
    a.pout -> BBAaAa.pin
    a.pout -> AaAaBB.pin
    BBAa.pout -> a.pin
    i0.pout -> a.pin
    i29.pout -> a.pin[19]
    a.pout -> i73.pin
    i8.pout -> a.pin[63]
    i72.pout -> a.pin
    i28.pout -> a.pin[38]
    i62.pout -> a.pin[67]
    a.pout[65] -> AaBBAa.pin
    i13.pout -> a.pin
    i5.pout -> a.pin
    a.pout -> i46.pin
    i32.pout -> a.pin
    i36.pout -> a.pin
    i3.pout -> a.pin[55]
    i71.pout -> a.pin[28]
    a.pout[52] -> i10.pin
    i39.pout -> a.pin[40]
    i22.pout -> a.pin
    a.pout -> i28.pin
    i50.pout -> a.pin[26]
    AaBBAa.pout -> a.pin[65]
    i49.pout -> a.pin[10]
    a.pout -> i70.pin
    i48.pout -> a.pin
    a.pout[64] -> i2.pin
    a.pout[53] -> BBBB.pin
    a.pout -> i35.pin
    i44.pout -> a.pin[17]
    i65.pout -> a.pin[29]
    a.pout[32] -> BBBBAa.pin
    i54.pout -> a.pin
    a.pout[6] -> i53.pin
    i64.pout -> a.pin[59]
    i56.pout -> a.pin[13]
    a.pout[50] -> AaBB.pin
    a.pout -> i39.pin
    i57.pout -> a.pin
    a.pout[25] -> BBAaBB.pin
    BBBB.pout -> a.pin[53]
    a.pout -> i41.pin
    i6.pout -> a.pin[48]
    i18.pout -> a.pin
    a.pout[28] -> i71.pin
    i59.pout -> a.pin
    a.pout[12] -> i59.pin
    i30.pout -> a.pin[42]
    i43.pout -> a.pin[22]
    a.pout[19] -> i29.pin
    i7.pout -> a.pin
    a.pout -> i33.pin
    a.pout[49] -> i40.pin
    i46.pout -> a.pin[9]
    i35.pout -> a.pin
    a.pout[5] -> i54.pin
    i68.pout -> a.pin[69]
    a.pout -> i21.pin
    a.pout[63] -> i8.pin
    a.pout[2] -> i66.pin
  }
  connections G1 {
    i12.pout -> a.pin[68]
    i53.pout -> a.pin[6]
    AaAaAa.pout -> a.pin[23]
    i10.pout -> a.pin
    a.pout[68] -> i12.pin
    i66.pout -> a.pin[2]
    a.pout[33] -> i38.pin
    AaBB.pout -> a.pin[50]
    i20.pout -> a.pin[18]
    i31.pout -> a.pin
    a.pout[34] -> i0.pin
    i21.pout -> a.pin
    a.pout -> i65.pin
    AaAaBB.pout -> a.pin[0]
    a.pout -> i34.pin
    i38.pout -> a.pin
    i15.pout -> a.pin
    a.pout[69] -> i68.pin
    a.pout[39] -> i18.pin
    i73.pout -> a.pin
    a.pout[42] -> i30.pin
    a.pout -> i43.pin
    i63.pout -> a.pin[56]
    BBAaBB.pout -> a.pin[25]
    i70.pout -> a.pin
    a.pout -> i26.pin
    a.pout -> i15.pin
    BBAaAa.pout -> a.pin
    a.pout -> i22.pin
    a.pout -> i49.pin
    i58.pout -> a.pin[8]
    a.pout -> i57.pin
    a.pout -> i13.pin
    i67.pout -> a.pin
    a.pout -> i24.pin
    a.pout -> BBAa.pin
    a.pout -> i32.pin
    i19.pout -> a.pin[15]
    a.pout -> i44.pin
    i52.pout -> a.pin
    i74.pout -> a.pin[60]
    a.pout[61] -> i31.pin
    a.pout -> i36.pin
    a.pout -> i5.pin
    a.pout[47] -> i61.pin
    a.pout[48] -> i6.pin
    a.pout[8] -> i58.pin
    a.pout[20] -> i55.pin
    a.pout[56] -> i63.pin
    a.pout[66] -> i14.pin
    a.pout -> i72.pin
    a.pout -> i67.pin
    a.pout[60] -> i74.pin
    i14.pout -> a.pin
    i24.pout -> a.pin
    a.pout -> i48.pin
    i55.pout -> a.pin[20]
    BBBBAa.pout -> a.pin[32]
    i33.pout -> a.pin
    a.pout[26] -> i50.pin
    a.pout[21] -> i51.pin
    i37.pout -> a.pin[4]
    a.pout[23] -> AaAaAa.pin
    a.pout -> i37.pin
    a.pout -> i3.pin
    i51.pout -> a.pin[21]
    a.pout[59] -> i64.pin
    i26.pout -> a.pin
    i61.pout -> a.pin[47]
    i2.pout -> a.pin
  }
}
