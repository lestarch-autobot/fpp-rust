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
struct BBBBBB { x: U32, y: string size 80 }
enum T18 { X, Y }
type T16 = F32
array T13 = [5] F64
struct T10 { x: U32, y: string size 26 }
struct T6 { x: U32, y: string size 6 }
array AaAaBB = [3] U64
module M12 { enum AaBBBB { X, Y } }
enum T7 { X, Y }
module M2 { enum T1 { X, Y } }
struct T19 { x: U32, y: string size 63 }
type AaBB = U8
struct T2 { x: U32, y: string size 39 }
struct T3 { x: U32, y: string size 1 }
state machine SM0 {
  signal s0: T7
  signal s2: M2.T1
  signal s4: T16
  signal s5: T13
  signal s8: AaAaBB
  signal s12: M12.AaBBBB
  signal s15: AaBB
  signal s16: T6
  signal z
  state S
  initial enter S
}
state machine SM1 {
  signal s6: T19
  signal s7: T2
  signal s11: T3
  signal s14: BBBBBB
  signal z
  state S
  initial enter S
}
state machine SM2 {
  signal s1: string size 5
  signal s3: T18
  signal s9: T10
  signal s10: bool
  signal s13: string size SZ
  signal z
  state S
  initial enter S
}
active component C {
  state machine instance i0: SM0
  state machine instance i1: SM1
  state machine instance i2: SM2
}
