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
passive component C { telemetry port tlmOut
 time get port timeGetOut
 telemetry A: U32
 telemetry B: F64 }
instance c: C base id 0x10
topology T { instance c
  telemetry packets P { packet P1 id 0 group 1 { c.A }
     packet P2 group 2 { c.B } } omit { }
}
