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
  sync input port pin: [12] P
  output port pout: [12] P
  match pout with pin
}
passive component B {
  sync input port pin: [2] P
  output port pout: [2] P
}
instance a: A base id 0x100
instance AaAaBB: B base id 4096
instance i8: B base id 4352
instance i13: B base id 4608
instance i12: B base id 4864
instance AaAaAa: B base id 5120
instance i5: B base id 5376
instance i6: B base id 5632
instance AaAa: B base id 5888
instance BBAaBB: B base id 6144
topology T {
  instance a
  instance AaAaBB
  instance i13
  instance i12
  instance BBAaBB
  instance AaAa
  instance AaAaAa
  instance i8
  instance i5
  instance i6
  connections G0 {
    a.pout[2] -> AaAaAa.pin
    AaAa.pout -> a.pin
    a.pout -> i6.pin
    i6.pout -> a.pin
    BBAaBB.pout -> a.pin
    a.pout[8] -> BBAaBB.pin
    i12.pout -> a.pin[10]
  }
  connections G1 {
    AaAaBB.pout -> a.pin
    i13.pout -> a.pin[9]
    AaAaAa.pout -> a.pin[2]
    i8.pout -> a.pin[5]
    a.pout -> AaAa.pin
    a.pout -> i5.pin
    a.pout -> AaAaBB.pin
  }
  connections G2 {
    a.pout[9] -> i13.pin
    a.pout[0] -> AaAaBB.pin[1]
    a.pout[5] -> i8.pin
    a.pout[10] -> i12.pin
    i8.pout[1] -> a.pin[0]
    i5.pout -> a.pin
  }
}
