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
passive component Src {
  sync input port a: [40] Fw.Time
}
passive component C { sync input port p: Fw.Time }
instance src: Src base id 0x100
instance t4: C base id 0x1000
instance t0: C base id 0x1100
instance t1: C base id 0x1200
instance t3: C base id 0x1300
instance t2: C base id 0x1400
instance t7: C base id 0x1500
instance t8: C base id 0x1600
instance t5: C base id 0x1700
instance t6: C base id 0x1800
topology T {
  instance src
  instance t4
  instance t0
  instance t3
  instance t2
  instance t7
  instance t5
  instance t6
  text event connections instance src { t4, t0, t1, t3, t2, t7, t8, t5, t6 }
}
