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
  sync input port pin: [8] P
  output port pout: [8] P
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
topology T {
  instance a
  instance i0
  instance i3
  instance i2
  instance i4
  instance i1
  connections G0 {
    i4.pout -> a.pin[3]
    a.pout -> i0.pin[1]
    i0.pout[1] -> a.pin
    a.pout[6] -> i3.pin
    i1.pout -> a.pin
    a.pout[4] -> i1.pin
  }
  connections G1 {
    i2.pout -> a.pin
    i3.pout -> a.pin[6]
    a.pout[3] -> i4.pin
    a.pout -> i0.pin
    i0.pout -> a.pin[0]
    a.pout -> i2.pin
  }
}
