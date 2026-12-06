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
  async command C__ opcode 0x200003400
  async command C_Rhh8 opcode 0x2400
  async command C_02 opcode 0x13c00
  async command C_ZN opcode 0x10000013f
  async command C_MW1OdlIIp opcode 0x180
  async command C_9_w opcode 0x12000
  async command C_b9Yp opcode 0x200001000
  async command C_pzu opcode 0x10000
  async command C_1fJn opcode 0x100a0
  async command C_OxgKAUz5PWt opcode 0x1
  sync command C_3__LTH3x opcode 0x100000001
  sync command C_tNXegMRJUXno opcode 0x100000006
  sync command C_S5X opcode 0x1800
  async command C_yI4S7k8uwm opcode 0x100002bff
  async command C_0c0oU opcode 0x1000001ff
  sync command C_g2k opcode 0x1000e
  async command C_tCyNUx opcode 0x100000003
}
