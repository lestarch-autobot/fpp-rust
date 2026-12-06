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
  sync input port p_WULZFp: P
  sync input port p_Ca: P
  sync input port p_Qg80ianUMvs5: P
  sync input port p_fFzSZ3Mg: P
  sync input port p_EUVxyf_GUzB: P
  sync input port p_TF2sMWjgV2o: P
}
interface J {
  sync input port p_Qg80ianUMvs5: Q
  sync input port p_TF2sMWjgV2o: P
  sync input port p_fFzSZ3Mg: P
}
passive component C {
  import I
  import J
}
