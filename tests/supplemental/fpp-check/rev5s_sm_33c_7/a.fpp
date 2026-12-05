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
struct T12 { x: U32, y: string size 54 }
array T26 = [5] bool
struct AaAaAa { x: U32, y: string size 17 }
enum T16 { X, Y }
type T22 = bool
module M12 { enum T34 { X, Y } }
enum T10 { X, Y }
array T32 = [5] I64
enum T37 { X, Y }
array AaAaBB = [1] I8
array T30 = [5] F64
type T20 = I8
type T35 = U16
module M23 { enum AaBBAa { X, Y } }
struct BBAaAa { x: U32, y: string size 64 }
array T23 = [4] I16
type T18 = F64
array T31 = [3] I64
array T21 = [2] F64
type T17 = U32
enum T2 { X, Y }
struct T11 { x: U32, y: string size 12 }
type T36 = U32
enum BBBBAa { X, Y }
type T25 = string size 7
struct T19 { x: U32, y: string size 51 }
state machine SM0 {
  signal s0: T22
  signal s1: T32
  signal s2: T12
  signal s3: T11
  signal s4: BBBBAa
  signal s5: T26
  signal s6: T31
  signal s7: T30
  signal s8: T35
  signal s9: string size 80
  signal s10: BBAaAa
  signal s11: T18
  signal s12: M12.T34
  signal s13: F32
  signal s14: T25
  signal s15: string size 80
  signal s16: T21
  signal s17: AaAaBB
  signal s18: T16
  signal s19: T23
  signal s20: T37
  signal s21: string size 1
  signal s22: T19
  signal s23: M23.AaBBAa
  signal s24: T10
  signal s25: T20
  signal s26: T2
  signal s27: U32
  signal s28: string size 5
  signal s29: I8
  signal s30: AaAaAa
  signal s31: T17
  signal s32: T36
  signal z
  state S
  initial enter S
}
active component C {
  state machine instance i0: SM0
}
