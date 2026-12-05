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
enum T10 { X, Y }
enum T2 { X, Y }
type T9 = U8
array T14 = [3] I32
enum T8 { X, Y }
enum T5 { X, Y }
enum T6 { X, Y }
type T4 = U64
struct T7 { x: U32, y: string size 16 }
enum T12 { X, Y }
struct T0 { x: U32, y: string size 39 }
state machine SM0 {
  signal s0: T0
  signal s1: I32
  signal s2: T2
  signal s3: string size 5
  signal s4: T4
  signal s5: T5
  signal s6: T6
  signal s7: T7
  signal s8: T8
  signal s9: T9
  signal s10: T10
  signal s11: F64
  signal s12: T12
  signal s13: string size SZ
  signal s14: T14
  signal s15: I8
  signal s16: I32
  signal z
  state S
  initial enter S
}
active component C {
  state machine instance i0: SM0
}
