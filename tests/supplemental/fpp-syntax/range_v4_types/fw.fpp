module Fw {
  port Cmd
  port CmdReg
  port CmdResponse
  port Log
  port LogText
  port Tlm
  port PrmGet
  port PrmSet
  port Time
}
type FwOpcodeType = U32
type FwChanIdType = U32
type FwEventIdType = U32
type FwPrmIdType = U32
type FwSizeStoreType = U16
type FwSizeType = U32
type FwIndexType = I32
