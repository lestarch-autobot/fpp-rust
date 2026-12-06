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
  sync command C16 opcode 0x6800
  async command C18 opcode 0x13000
  async command C4 opcode 0x10000035f
  async command C13 opcode 0x100000009
  async command C20 opcode 0x16400
  async command C8 opcode 0x1000a
  async command C27 opcode 0x12c00
  async command C7 opcode 0x1e0
  async command C1 opcode 0x200002000
  sync command C2 opcode 0x100000020
  async command C21 opcode 0x200007800
  sync command C17 opcode 0x13400
  async command C30 opcode 0x100000017
  sync command C6 opcode 0x100000002
  async command C25 opcode 0x80
  sync command C9 opcode 0x1000073ff
  async command C26 opcode 0x40
  sync command C24 opcode 0xe
  async command C19 opcode 0x17000
  async command C15 opcode 0x100004800
  async command C31 opcode 0x1f
  sync command C32 opcode 0x2e0
  async command C3 opcode 0x102c0
  async command C11 opcode 0x10007
  async command C0 opcode 0x10000000f
  async command C28 opcode 0x100000011
  async command C5 opcode 0xffffffff
  async command C29 opcode 0x200005000
  async command C22 opcode 0x100a0
  async command C10 opcode 0x1000053ff
  async command C23 opcode 0x18000
  sync command C12 opcode 0x1800
  async command C14 opcode 0x200000260
}
