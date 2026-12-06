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
  telemetry Ch_Td6: U32 id 0x1000d
  telemetry Ch_qQbJWBDC: U32 id 0x14000
  telemetry Ch_B: U32 id 0x2000000e0
  telemetry Ch_cTnfH9HC: U32 id 0x1000001bf
  telemetry Ch_qzs: U32 id 0x10004
  telemetry Ch_WZj7GrsPOc4: U32 id 0x10180
  telemetry Ch_hZJWKvl: U32 id 0x1000a
  telemetry Ch_t: U32 id 0x10000005f
  telemetry Ch_MVN4jfBjU: U32 id 0x10006
  telemetry Ch_y: U32 id 0x100002000
  telemetry Ch_QZqI: U32 id 0x10009
  telemetry Ch_lLI6BoaN4AjQ: U32 id 0x2000001e0
  telemetry Ch_e8h: U32 id 0x100000005
  telemetry Ch_rkhpdn0t_5: U32 id 0xb
  telemetry Ch_C: U32 id 0xffffffff
  telemetry Ch__rCvZz8X5Vo: U32 id 0x10400
  telemetry Ch_w8GlLR_6bsN: U32 id 0x1000007ff
}
instance c: C base id 0x100
instance d: C base id 0x200
topology T {
  instance c
  instance d
  telemetry packets P {
    packet A id 0 group 0 { c.Ch_Td6 c.Ch_WZj7GrsPOc4 c.Ch_w8GlLR_6bsN c.Ch_lLI6BoaN4AjQ c.Ch_y c.Ch__rCvZz8X5Vo c.Ch_MVN4jfBjU c.Ch_B c.Ch_hZJWKvl c.Ch_t c.Ch_rkhpdn0t_5 c.Ch_qzs c.Ch_cTnfH9HC }
  } omit {  }
}
