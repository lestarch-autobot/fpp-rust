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
array T7 = [1] U8
enum T16 { X, Y }
type T55 = F32
enum T29 { X, Y }
type T34 = U16
array T36 = [2] U8
enum T2 { X, Y }
struct T59 { x: U32, y: string size 79 }
struct T54 { x: U32, y: string size 52 }
array T38 = [5] U8
array T30 = [1] U8
type T67 = F32
array T23 = [1] I8
module M5 { enum T5 { X, Y } }
type T48 = U16
enum T9 { X, Y }
enum T13 { X, Y }
enum T35 { X, Y }
type T10 = F32
module M46 { enum T46 { X, Y } }
enum T18 { X, Y }
array T52 = [1] I32
struct T22 { x: U32, y: string size 66 }
module M64 { enum T64 { X, Y } }
enum T20 { X, Y }
module M21 { enum T21 { X, Y } }
enum T8 { X, Y }
type T43 = string size 7
type T11 = U32
struct T15 { x: U32, y: string size 66 }
module M33 { enum T33 { X, Y } }
enum T26 { X, Y }
module M27 { enum T27 { X, Y } }
type T42 = string size 7
enum T6 { X, Y }
enum T19 { X, Y }
struct T39 { x: U32, y: string size 56 }
array T51 = [2] I64
struct T56 { x: U32, y: string size 11 }
type T50 = I16
type T25 = U8
type T24 = U16
struct T63 { x: U32, y: string size 53 }
type T14 = U64
array T62 = [1] I16
enum T47 { X, Y }
enum T31 { X, Y }
struct T40 { x: U32, y: string size 46 }
module M68 { enum T68 { X, Y } }
type T17 = U64
state machine SM0 {
  signal s0: U8
  signal s1: string size 80
  signal s2: T2
  signal s5: M5.T5
  signal s9: T9
  signal s11: T11
  signal s14: T14
  signal s21: M21.T21
  signal s25: T25
  signal s27: M27.T27
  signal s29: T29
  signal s32: U16
  signal s33: M33.T33
  signal s35: T35
  signal s36: T36
  signal s40: T40
  signal s42: T42
  signal s49: string size 1
  signal s52: T52
  signal s54: T54
  signal s60: string size 5
  signal s62: T62
  signal s63: T63
  signal s64: M64.T64
  signal s67: T67
  signal s68: M68.T68
  signal z
  state S
  initial enter S
}
state machine SM1 {
  signal s6: T6
  signal s10: T10
  signal s15: T15
  signal s16: T16
  signal s17: T17
  signal s20: T20
  signal s22: T22
  signal s26: T26
  signal s34: T34
  signal s37: U32
  signal s38: T38
  signal s41: I32
  signal s45: string size 1
  signal s50: T50
  signal s51: T51
  signal s53: I32
  signal s55: T55
  signal s57: U32
  signal s59: T59
  signal z
  state S
  initial enter S
}
state machine SM2 {
  signal s3: string size 5
  signal s4: string size SZ
  signal s7: T7
  signal s8: T8
  signal s12: string size SZ
  signal s13: T13
  signal s18: T18
  signal s19: T19
  signal s23: T23
  signal s24: T24
  signal s28: U32
  signal s30: T30
  signal s31: T31
  signal s39: T39
  signal s43: T43
  signal s44: I64
  signal s46: M46.T46
  signal s47: T47
  signal s48: T48
  signal s56: T56
  signal s58: I64
  signal s61: string size 5
  signal s65: F32
  signal s66: U32
  signal s69: I8
  signal z
  state S
  initial enter S
}
queued component C {
  state machine instance i0: SM0
  state machine instance i1: SM1
  state machine instance i2: SM2
  state machine instance k0: SM0 priority 0
  state machine instance k2: SM2 priority 2
}
