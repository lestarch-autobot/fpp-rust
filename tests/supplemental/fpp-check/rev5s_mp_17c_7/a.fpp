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
  sync input port pin: [20] P
  output port pout: [20] P
  match pout with pin
}
passive component B {
  sync input port pin: [2] P
  output port pout: [2] P
}
instance a: A base id 0x100
instance i3: B base id 4096
instance BBAaAa: B base id 4352
instance i13: B base id 4608
instance i20: B base id 4864
instance AaBBBB: B base id 5120
instance i5: B base id 5376
instance i8: B base id 5632
instance AaBBAa: B base id 5888
instance i17: B base id 6144
instance i11: B base id 6400
instance i14: B base id 6656
instance i19: B base id 6912
instance i0: B base id 7168
instance i18: B base id 7424
instance i4: B base id 7680
instance AaBB: B base id 7936
instance BBBB: B base id 8192
topology T {
  instance a
  instance i17
  instance i0
  instance BBAaAa
  instance i8
  instance i20
  instance i13
  instance i3
  instance AaBB
  instance AaBBBB
  instance BBBB
  instance i5
  instance i19
  instance AaBBAa
  instance i11
  instance i4
  instance i18
  instance i14
  connections G0 {
    a.pout[1] -> AaBBBB.pin
    i18.pout -> a.pin
    AaBBAa.pout -> a.pin
    i14.pout -> a.pin[7]
    AaBB.pout -> a.pin
    a.pout[2] -> BBAaAa.pin
    a.pout -> i3.pin
    a.pout[11] -> i11.pin
    a.pout -> i20.pin
    i8.pout -> a.pin
    a.pout[8] -> i4.pin
    a.pout -> i8.pin
    a.pout -> AaBB.pin
    a.pout[6] -> i13.pin
    a.pout[12] -> i5.pin
    i20.pout -> a.pin
    a.pout -> i14.pin
    a.pout -> AaBBAa.pin
    i5.pout -> a.pin[12]
    a.pout[16] -> i19.pin
    a.pout[0] -> i3.pin[1]
    a.pout -> i18.pin
    BBAaAa.pout[1] -> a.pin[0]
    i11.pout -> a.pin[11]
    i4.pout -> a.pin
    i19.pout -> a.pin
    a.pout -> i17.pin
    i13.pout -> a.pin[6]
    BBBB.pout -> a.pin[15]
    i3.pout -> a.pin
    a.pout -> i0.pin
    BBAaAa.pout -> a.pin
    AaBBBB.pout -> a.pin[1]
    i0.pout -> a.pin[5]
    i17.pout -> a.pin
    a.pout[15] -> BBBB.pin
  }
}
