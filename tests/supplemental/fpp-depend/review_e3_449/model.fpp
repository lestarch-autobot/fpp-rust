type FwSizeStoreType = U16
type FwSizeType = U64
type FwOpcodeType = U32
type FwEventIdType = U32
type FwChanIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwEnumStoreType = I32
type FwIndexType = I16
type FwSignedSizeType = I64
type FwPacketDescriptorType = U16
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwTlmPacketizeIdType = U16
type FwTraceIdType = U32
type FwAssertArgType = I32
type FwQueuePriorityType = I32
type FwTaskPriorityType = I32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
module Fw { port Cmd; port CmdReg; port CmdResponse; port Log; port LogText; port Time; port Tlm; port PrmGet; port PrmSet
 enum CmdResponse { OK } ; enum ParamValid { VALID }; enum DeserialStatus { OK }; enum Enabled { DISABLED, ENABLED } }
state machine SM {
  action a1
  action a2: U32
  guard g
  signal s1
  signal s2: U32
  initial enter S1
  state S1 { entry do { a1 }
    initial enter S11
    state S11 { on s1 if g do { a1 } enter S2 }
    choice Ch { if g do { a1 } enter S11 else enter S2 }
    on s2 do { a2 } enter Ch
  }
  state S2 { exit do { a1 }
 on s1 enter S1 }
}
active component A {
  state machine instance m1: SM priority 3 drop
  state machine instance m2: SM
}
