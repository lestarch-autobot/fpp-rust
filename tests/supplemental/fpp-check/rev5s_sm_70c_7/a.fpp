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
struct AaAaAa { x: U32, y: string size 31 }
type T28 = U32
struct T67 { x: U32, y: string size 8 }
enum T33 { X, Y }
array T42 = [3] F32
type T12 = I64
type T60 = U16
array T52 = [2] U32
module M40 { enum T58 { X, Y } }
type T66 = U16
array T54 = [5] U16
array T41 = [3] F64
module M41 { enum T71 { X, Y } }
type T49 = I32
struct T24 { x: U32, y: string size 70 }
array BBBBAa = [5] I32
type T62 = I16
array T20 = [4] I32
module M32 { enum T25 { X, Y } }
type T2 = U16
enum T1 { X, Y }
module M53 { enum T31 { X, Y } }
type T57 = U8
module M60 { enum T68 { X, Y } }
enum T59 { X, Y }
module M0 { enum T4 { X, Y } }
struct T26 { x: U32, y: string size 27 }
module M7 { enum T21 { X, Y } }
enum T38 { X, Y }
array T64 = [5] I8
struct AaBBAa { x: U32, y: string size 52 }
struct T61 { x: U32, y: string size 66 }
struct T39 { x: U32, y: string size 82 }
struct T43 { x: U32, y: string size 34 }
module M50 { enum T3 { X, Y } }
struct T69 { x: U32, y: string size 86 }
enum T35 { X, Y }
type T22 = I8
struct BBBBBB { x: U32, y: string size 68 }
struct T53 { x: U32, y: string size 44 }
struct T63 { x: U32, y: string size 55 }
type T0 = U32
state machine SM0 {
  signal s0: M0.T4
  signal s1: BBBBAa
  signal s2: U32
  signal s3: string size SZ
  signal s4: T67
  signal s5: bool
  signal s6: AaAaAa
  signal s7: M7.T21
  signal s8: T33
  signal s9: I64
  signal s10: U8
  signal s11: string size 5
  signal s12: T60
  signal s13: T57
  signal s14: T20
  signal s15: AaBBAa
  signal s16: string size 1
  signal s17: U64
  signal s18: T59
  signal s19: T24
  signal s20: T0
  signal s21: T39
  signal s22: T35
  signal s23: bool
  signal s24: F32
  signal s25: T43
  signal s26: T63
  signal s27: T22
  signal s28: string size 1
  signal s29: string size SZ
  signal s30: T52
  signal s31: string size 1
  signal s32: M32.T25
  signal s33: T61
  signal s34: T69
  signal s35: T1
  signal s36: bool
  signal s37: string size 80
  signal s38: T54
  signal s39: T53
  signal s40: M40.T58
  signal s41: M41.T71
  signal s42: string size SZ
  signal s43: T38
  signal s44: T26
  signal s45: T64
  signal s46: string size 5
  signal s47: string size 80
  signal s48: U16
  signal s49: T12
  signal s50: M50.T3
  signal s51: I8
  signal s52: string size 5
  signal s53: M53.T31
  signal s54: T66
  signal s55: T28
  signal s56: T41
  signal s57: string size 5
  signal s58: string size 1
  signal s59: BBBBBB
  signal s60: M60.T68
  signal s61: I32
  signal s62: F64
  signal s63: string size 1
  signal s64: string size 1
  signal s65: T49
  signal s66: T42
  signal s67: T62
  signal s68: T2
  signal s69: string size SZ
  signal z
  state S
  initial enter S
}
active component C {
  state machine instance i0: SM0
}
