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
instance tAaAaBBBBAaAa: C base id 0x1000
instance tAaAaAaAaAaAa: C base id 0x1100
instance tAaBBAaBBBBBB: C base id 0x1200
instance tAaAaAaBBAaAa: C base id 0x1300
instance tAaAaBBBBBBAa: C base id 0x1400
instance tAaAaAaAaBBBB: C base id 0x1500
instance tAaBBAaAaBBBB: C base id 0x1600
instance tAaAaBBBBBBBB: C base id 0x1700
instance tAaBBAaAaAaAa: C base id 0x1800
instance tAaBBBBBBBBBB: C base id 0x1900
instance tAaAaBBBBAaBB: C base id 0x1a00
instance tAaAaAaAaAaBB: C base id 0x1b00
instance tAaAaBBAaAaAa: C base id 0x1c00
instance tAaBBAaAaAaBB: C base id 0x1d00
instance tAaAaAaAaBBAa: C base id 0x1e00
instance tAaBBBBAaBBAa: C base id 0x1f00
instance tAaAaBBAaBBBB: C base id 0x2000
instance tAaBBAaBBAaAa: C base id 0x2100
instance tAaBBBBAaAaAa: C base id 0x2200
instance tAaAaAaBBBBAa: C base id 0x2300
instance tAaAaBBAaAaBB: C base id 0x2400
instance tAaAaAaBBAaBB: C base id 0x2500
instance tAaBBAaBBBBAa: C base id 0x2600
instance tAaBBAaBBAaBB: C base id 0x2700
instance tAaBBBBBBAaAa: C base id 0x2800
instance tAaBBBBAaAaBB: C base id 0x2900
instance tAaBBBBAaBBBB: C base id 0x2a00
instance tAaAaAaBBBBBB: C base id 0x2b00
instance tBBAaAaAaAaAa: C base id 0x2c00
instance tAaAaBBAaBBAa: C base id 0x2d00
instance tAaBBAaAaBBAa: C base id 0x2e00
instance tAaBBBBBBBBAa: C base id 0x2f00
instance tAaBBBBBBAaBB: C base id 0x3000
topology T {
  instance src
  instance tAaAaBBBBAaAa
  instance tAaAaAaAaAaAa
  instance tAaBBAaBBBBBB
  instance tAaAaAaBBAaAa
  instance tAaAaBBBBBBAa
  instance tAaAaAaAaBBBB
  instance tAaBBAaAaBBBB
  instance tAaAaBBBBBBBB
  instance tAaBBAaAaAaAa
  instance tAaAaBBBBAaBB
  instance tAaAaAaAaAaBB
  instance tAaAaBBAaAaAa
  instance tAaBBAaAaAaBB
  instance tAaAaAaAaBBAa
  instance tAaBBBBAaBBAa
  instance tAaAaBBAaBBBB
  instance tAaBBAaBBAaAa
  instance tAaBBBBAaAaAa
  instance tAaAaAaBBBBAa
  instance tAaAaBBAaAaBB
  instance tAaAaAaBBAaBB
  instance tAaBBAaBBBBAa
  instance tAaBBAaBBAaBB
  instance tAaBBBBBBAaAa
  instance tAaBBBBAaAaBB
  instance tAaBBBBAaBBBB
  instance tBBAaAaAaAaAa
  instance tAaAaBBAaBBAa
  instance tAaBBAaAaBBAa
  instance tAaBBBBBBBBAa
  instance tAaBBBBBBAaBB
  time connections instance src { tAaAaBBBBAaAa, tAaAaAaAaAaAa, tAaBBAaBBBBBB, tAaAaAaBBAaAa, tAaAaBBBBBBAa, tAaAaAaAaBBBB, tAaBBAaAaBBBB, tAaAaBBBBBBBB, tAaBBAaAaAaAa, tAaBBBBBBBBBB, tAaAaBBBBAaBB, tAaAaAaAaAaBB, tAaAaBBAaAaAa, tAaBBAaAaAaBB, tAaAaAaAaBBAa, tAaBBBBAaBBAa, tAaAaBBAaBBBB, tAaBBAaBBAaAa, tAaBBBBAaAaAa, tAaAaAaBBBBAa, tAaAaBBAaAaBB, tAaAaAaBBAaBB, tAaBBAaBBBBAa, tAaBBAaBBAaBB, tAaBBBBBBAaAa, tAaBBBBAaAaBB, tAaBBBBAaBBBB, tAaAaAaBBBBBB, tBBAaAaAaAaAa, tAaAaBBAaBBAa, tAaBBAaAaBBAa, tAaBBBBBBBBAa, tAaBBBBBBAaBB }
}
