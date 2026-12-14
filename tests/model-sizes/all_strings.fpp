type FwSizeStoreType = U16
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwTlmPacketizeIdType = U16
type FwPacketDescriptorType = U16
type FwIdType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwDpPriorityType = U32
type FwSizeType = U64
type FwQueuePriorityType = U32
type FwSignedSizeType = I64
type FwEnumStoreType = I32
type FwTaskPriorityType = U32
type FwIndexType = I16
type FwAssertArgType = I32
type FwTraceIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
constant FW_OBJ_SIMPLE_REG_BUFF_SIZE = 255
constant FW_QUEUE_SIMPLE_QUEUE_ENTRIES = 16
constant FW_ASSERT_COUNT_MAX = 10
constant FW_CONTEXT_DONT_CARE = 0xFF
constant FW_SERIALIZE_TRUE_VALUE = 0xFF
constant FW_SERIALIZE_FALSE_VALUE = 0x00
module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port Time
  port Tlm
  port PrmGet
  port PrmSet
  port DpRequest
  port DpResponse
  port DpSend
  port DpGet
  enum DpState { UNTRANSMITTED, PARTIAL, TRANSMITTED }
  enum SerialStatus { OK }
  enum DeserialStatus { OK }
  enum Enabled { DISABLED, ENABLED }
  enum ParamValid { INVALID, VALID }
  enum CmdResponse { OK }
  enum Wait { WAIT, NO_WAIT }
  enum Success { FAILURE, SUCCESS }
  enum TlmValid { INVALID, VALID }
  enum Active { ACTIVE, INACTIVE }
  struct TimeValue { seconds: U32 }
  struct TimeIntervalValue { seconds: U32 }
  module DpCfg { enum ProcType { A } }
}
constant c = 1
constant sum = c + 1
constant elements = [ 1, 2 ]
enum E : U64 { X = 1, Y = 0 }
array A = [3] U8
array Inner = [2] U8
array Outer = [2] Inner
array Strings = [2] string size 4
array Wide = [3] string size 2147483647
array Defaulted = [2] U32 default 7
struct St { m: [2] U32, s: string size 2147483647, e: E }
type Str = string size 2147483647
constant size_of = sizeof(A) + sizeof(St)
port P
port R(s: string size 2147483647, a: A, o: Outer)
state machine M {
  action act
  signal sig
  initial enter S
  state S { on sig do { act } enter T }
  state T
}
passive component C {
  output port q: [2] P
  sync input port r: [2] P
  output port matched_out: [2] P
  sync input port matched_in: [2] P
  match matched_out with matched_in
  output port numbered: [2] P
}
active component Act {
  async input port a: [2] P priority 1
  internal port ip(x: U32) priority 1
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product request port productRequestOut
  async product recv port productRecvIn priority 1
  product send port productSendOut
  async command CMD(s: string size 2147483647) opcode 1 priority 1
  event Ev(a: U32) severity activity high id 1 format "{}" throttle 3
  event Timed severity warning low format "x" throttle 2 every { seconds = 1, useconds = 1 }
  telemetry Ch: U32 id 1 low { red 1 }
  telemetry Arr: A
  telemetry Struct: St
  param Prm: U32 default 1 id 1 set opcode 32 save opcode 33
  param ArrPrm: A
  product record Rec: U32 id 1
  product record Many: A array
  product container Cont id 2 default priority 1
  state machine instance sm: M priority 1
}
instance c1: C base id 268435456
instance c2: C base id 0x20000000
instance act: Act base id 0x30000000 queue size 10 stack size 1024 priority 1 cpu 1
passive component TimeSrc { sync input port t: Fw.Time }
instance ts: TimeSrc base id 0x40000000
deployment topology T {
  instance c1
  instance c2
  instance act
  instance ts
  connections G {
    c1.q[0] -> c2.r[0]
    c1.numbered -> c2.r
    c2.numbered -> act.a
  }
  time connections instance ts
  telemetry packets Pk {
    packet One id 0 group 0 { act.Ch }
    packet Two group 1 { act.Arr
      act.Struct }
  } omit { }
}
