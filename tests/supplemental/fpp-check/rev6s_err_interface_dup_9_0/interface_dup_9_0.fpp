module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Log
 port LogText
 port Tlm
 port Time
 port PrmGet
 port PrmSet
 port DpRequest
 port DpResponse
 port DpSend
 port DpGet }
type FwSizeStoreType = U16
type FwEnumStoreType = I32
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwSizeType = U32
type FwTlmPacketizeIdType = U16
type FwIndexType = I32
type FwQueuePriorityType = U32
type FwTaskPriorityType = U32
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwPacketDescriptorType = U32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
port P
port Q
interface I {
  sync input port p_4r8QJj1Tq9d: P
  sync input port p_8K8: P
  sync input port p_Wm5zgYGmSC: P
  sync input port p_J5L: P
  sync input port p_RWvmDNw2UM45: P
  sync input port p_UFgi: P
  sync input port p_n5dPElmOqF: P
  sync input port p_CbiYlUwkDJg: P
  sync input port p_niDR241h1Lt: P
}
interface J {
  sync input port p_Wm5zgYGmSC: P
  sync input port p_RWvmDNw2UM45: Q
  sync input port p_niDR241h1Lt: Q
  sync input port p_8K8: Q
}
passive component C {
  import I
  import J
}
