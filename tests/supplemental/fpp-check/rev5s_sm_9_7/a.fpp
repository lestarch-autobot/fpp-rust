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
constant SZ = 12
array T0 = [2] I64
struct T1 { x: U32, y: string size 8 }
module M4 { enum T4 { X, Y } }
array T5 = [1] U64
type T2 = I16
type T7 = I64
struct T8 { x: U32, y: string size 18 }
enum T3 { X, Y }
state machine SM0 {
  signal s3: T3
  signal s6: string size 1
  signal s8: T8
  signal z
  state S
  initial enter S
}
state machine SM1 {
  signal s4: M4.T4
  signal s5: T5
  signal z
  state S
  initial enter S
}
state machine SM2 {
  signal z
  state S
  initial enter S
}
state machine SM3 {
  signal s2: T2
  signal z
  state S
  initial enter S
}
state machine SM4 {
  signal s0: T0
  signal z
  state S
  initial enter S
}
state machine SM5 {
  signal s1: T1
  signal s7: T7
  signal z
  state S
  initial enter S
}
queued component C {
  state machine instance i0: SM0
  state machine instance i1: SM1
  state machine instance i2: SM2
  state machine instance i3: SM3
  state machine instance i4: SM4
  state machine instance i5: SM5
}
