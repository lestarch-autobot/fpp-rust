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
struct T7 { x: U32, y: string size 21 }
type T26 = F64
enum T20 { X, Y }
module M3 { enum T3 { X, Y } }
enum T2 { X, Y }
array T4 = [4] I32
module M6 { enum T6 { X, Y } }
type T11 = F32
array T17 = [1] I16
enum T14 { X, Y }
enum T12 { X, Y }
type T23 = U32
module M27 { enum T27 { X, Y } }
struct T10 { x: U32, y: string size 61 }
module M25 { enum T25 { X, Y } }
array T8 = [2] I8
type T0 = F32
array T9 = [5] I32
type T22 = U8
state machine SM0 {
  signal s2: T2
  signal s9: T9
  signal s15: string size SZ
  signal s26: T26
  signal z
  state S
  initial enter S
}
state machine SM1 {
  signal s1: U32
  signal s7: T7
  signal s8: T8
  signal s13: F64
  signal s19: string size SZ
  signal s25: M25.T25
  signal s28: string size SZ
  signal s32: string size SZ
  signal z
  state S
  initial enter S
}
state machine SM2 {
  signal s0: T0
  signal s3: M3.T3
  signal s4: T4
  signal s12: T12
  signal s23: T23
  signal s31: U8
  signal z
  state S
  initial enter S
}
state machine SM3 {
  signal s11: T11
  signal s16: U64
  signal s22: T22
  signal s27: M27.T27
  signal z
  state S
  initial enter S
}
state machine SM4 {
  signal s5: U8
  signal s6: M6.T6
  signal s14: T14
  signal s17: T17
  signal s18: string size 1
  signal s24: string size 5
  signal s30: U8
  signal z
  state S
  initial enter S
}
state machine SM5 {
  signal s10: T10
  signal s20: T20
  signal s21: F32
  signal s29: string size 5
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
  state machine instance k1: SM1 priority 1
  state machine instance k4: SM4 priority 4
}
