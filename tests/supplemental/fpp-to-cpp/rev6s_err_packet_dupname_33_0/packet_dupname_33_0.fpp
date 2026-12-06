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
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port logOut
  text event port logTextOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  product send port dpSend
  product request port dpReq
  sync product recv port dpRecv
  product get port dpGet
  telemetry X: U32
}
instance c: C base id 0x100
topology T {
  instance c
  telemetry packets P {
    packet PkBBAaBBAa id 0x92fba group 0 { c.X }
    packet PkAaBBAaBB id 0xfc0f8 group 1 { c.X }
    packet PkBBBBBBBB id 0xed931 group 2 { c.X }
    packet PkAaBBAaAa id 0x4a84e group 0 { c.X }
    packet PkAaBBAaAa id 0x9f1f1 group 1 { c.X }
    packet PkAaBBAaAa id 0xaaca4 group 2 { c.X }
    packet PkBBAaBBAa id 0x1f7a9 group 0 { c.X }
    packet PkBBBBAaAa id 0x99e58 group 1 { c.X }
    packet PkAaBBAaAa id 0xefb53 group 2 { c.X }
    packet PkBBBBAaAa id 0xe6e26 group 0 { c.X }
    packet PkBBBBBBAa id 0x53553 group 1 { c.X }
    packet PkAaBBBBAa id 0x4cb72 group 2 { c.X }
    packet PkAaAaAaAa id 0xaa24b group 0 { c.X }
    packet PkBBAaAaBB id 0x2c9ae group 1 { c.X }
    packet PkBBBBBBBB id 0x673a3 group 2 { c.X }
    packet PkAaBBAaBB id 0x9ba36 group 0 { c.X }
    packet PkBBBBBBBB id 0xf2738 group 1 { c.X }
    packet PkAaAaBBAa id 0x3f6e2 group 2 { c.X }
    packet PkAaBBBBBB id 0x6b8a3 group 0 { c.X }
    packet PkAaBBAaAa id 0xc788d group 1 { c.X }
    packet PkAaBBBBAa id 0x69947 group 2 { c.X }
    packet PkBBAaAaBB id 0x97179 group 0 { c.X }
    packet PkBBAaAaAa id 0x68f14 group 1 { c.X }
    packet PkAaBBAaAa id 0xb8026 group 2 { c.X }
    packet PkBBAaAaBB id 0x69dfd group 0 { c.X }
    packet PkBBBBBBBB id 0x89180 group 1 { c.X }
    packet PkBBBBBBBB id 0x1709f group 2 { c.X }
    packet PkAaBBBBBB id 0xa003e group 0 { c.X }
    packet PkBBBBBBAa id 0xfaae4 group 1 { c.X }
    packet PkBBAaBBAa id 0x631e group 2 { c.X }
    packet PkBBAaAaBB id 0x67b8e group 0 { c.X }
    packet PkAaAaBBAa id 0x97def group 1 { c.X }
    packet PkAaBBAaAa id 0xb14a8 group 2 { c.X }
  }
}
