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
  telemetry Ch9: U32 id 0x61
  telemetry Ch4: U32 id 0x38
  telemetry Ch16: U32 id 0x2f
  telemetry Ch2: U32 id 0x3d
  telemetry Ch26: U32 id 0x44
  telemetry Ch14: U32 id 0x6e
  telemetry Ch29: U32 id 0x62
  telemetry Ch20: U32 id 0x7
  telemetry Ch22: U32 id 0x57
  telemetry Ch1: U32 id 0x79
  telemetry Ch24: U32 id 0x40
  telemetry Ch13: U32 id 0x6a
  telemetry Ch23: U32 id 0x53
  telemetry Ch0: U32 id 0x39
  telemetry Ch32: U32 id 0x3b
  telemetry Ch3: U32 id 0x1f
  telemetry Ch21: U32 id 0x0
  telemetry Ch27: U32 id 0x7d
  telemetry Ch30: U32 id 0x10
  telemetry Ch11: U32 id 0x7c
  telemetry Ch25: U32 id 0x23
  telemetry Ch5: U32 id 0x67
  telemetry Ch18: U32 id 0x60
  telemetry Ch10: U32 id 0x3e
  telemetry Ch6: U32 id 0x72
  telemetry Ch15: U32 id 0x19
  telemetry Ch19: U32 id 0x54
  telemetry Ch12: U32 id 0x21
  telemetry Ch17: U32 id 0x11
  telemetry Ch31: U32 id 0x70
  telemetry Ch28: U32 id 0x6b
  telemetry Ch8: U32 id 0xc
  telemetry Ch7: U32 id 0x4
}
instance c: C base id 0x100
instance d: C base id 0x200
topology T {
  instance c
  instance d
  telemetry packets P {
    packet A id 0 group 0 { c.Ch5 c.Ch1 c.Ch17 c.Ch25 c.Ch10 c.Ch24 c.Ch0 c.Ch6 }
  } omit {  }
}
