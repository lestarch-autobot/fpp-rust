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
passive component C {
  internal port p10
  internal port p9
  internal port p22
  internal port p12
  internal port p2
  internal port p1
  internal port p27
  internal port p25
  internal port p14
  internal port p13
  internal port p31
  internal port p30
  internal port p23
  internal port p29
  internal port p16
  internal port p26
  internal port p11
  internal port p15
  internal port p4
  internal port p0
  internal port p3
  internal port p5
  internal port p21
  internal port p18
  internal port p28
  internal port p17
  internal port p6
  internal port p19
  internal port p7
  internal port p24
  internal port p8
  internal port p32
  internal port p20
}
