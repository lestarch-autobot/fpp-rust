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
instance tAaAaBBBBAa: C base id 0x1000
instance tAaAaBBAaBB: C base id 0x1100
instance tBBAaAaAaAa: C base id 0x1200
instance tAaBBAaBBBB: C base id 0x1300
instance tAaAaBBBBBB: C base id 0x1400
instance tAaBBBBBBAa: C base id 0x1500
instance tAaBBBBAaAa: C base id 0x1600
instance tAaBBBBBBBB: C base id 0x1700
instance tAaAaBBAaAa: C base id 0x1800
instance tAaBBAaAaAa: C base id 0x1900
instance tAaAaAaAaAa: C base id 0x1a00
instance tAaBBAaAaBB: C base id 0x1b00
instance tAaAaAaBBBB: C base id 0x1c00
instance tAaAaAaBBAa: C base id 0x1d00
instance tAaAaAaAaBB: C base id 0x1e00
instance tAaBBBBAaBB: C base id 0x1f00
instance tAaBBAaBBAa: C base id 0x2000
topology T {
  instance src
  instance tAaAaBBBBAa
  instance tAaAaBBAaBB
  instance tBBAaAaAaAa
  instance tAaAaBBBBBB
  instance tAaBBBBBBAa
  instance tAaBBBBBBBB
  instance tAaBBAaAaAa
  instance tAaBBAaAaBB
  instance tAaAaAaBBBB
  instance tAaAaAaBBAa
  instance tAaAaAaAaBB
  instance tAaBBBBAaBB
  instance tAaBBAaBBAa
  text event connections instance src { tAaAaBBBBAa, tAaAaBBAaBB, tBBAaAaAaAa, tAaBBAaBBBB, tAaAaBBBBBB, tAaBBBBBBAa, tAaBBBBAaAa, tAaBBBBBBBB, tAaAaBBAaAa, tAaBBAaAaAa, tAaAaAaAaAa, tAaBBAaAaBB, tAaAaAaBBBB, tAaAaAaBBAa, tAaAaAaAaBB, tAaBBBBAaBB, tAaBBAaBBAa }
}
