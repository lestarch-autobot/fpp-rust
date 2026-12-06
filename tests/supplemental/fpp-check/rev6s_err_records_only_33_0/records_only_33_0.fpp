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
  product record R_9iDQ_: U32 id 0x9101
  product record R_XlCzkJH: U32 id 0xb2f31
  product record R_RJ9jDqza: U32 id 0x95704
  product record R_qI8CqS: U32 id 0x7ab29
  product record R_iSnCvx71KR: U32 id 0x9e29
  product record R_hsQBcHJqOXWD: U32 id 0xe34e1
  product record R_8BOb77EQ: U32 id 0x8b96d
  product record R_XjYbz: U32 id 0xeeac2
  product record R_cxqkf0e: U32 id 0xed39b
  product record R_0Ec: U32 id 0xb44bb
  product record R_h8XT: U32 id 0x87b31
  product record R_NXfKeh: U32 id 0xb80ab
  product record R_7dQTtSlO: U32 id 0xca196
  product record R_0C: U32 id 0x94cfd
  product record R_5: U32 id 0x642a8
  product record R_z1R: U32 id 0x942ca
  product record R_mpB7fPIGx0x: U32 id 0x3090e
  product record R_UEpjFVd: U32 id 0xe32e
  product record R_qDQsFxxq7: U32 id 0x84374
  product record R_gEKR7KMeFkMy: U32 id 0xae674
  product record R_Nr1yeqhaI60L: U32 id 0x168
  product record R_8: U32 id 0xd6af8
  product record R_8KKflS: U32 id 0x106fa
  product record R_4ZbwXRP_b: U32 id 0xdc431
  product record R_U_r: U32 id 0x4702b
  product record R_ivLLwGdVH: U32 id 0xed817
  product record R_lJZhhr: U32 id 0x23cb7
  product record R_jlv3C: U32 id 0x5bfc8
  product record R_FX3Sqgz12G2J: U32 id 0x947eb
  product record R_8sH: U32 id 0xb50b5
  product record R_sX3Q2: U32 id 0x6473c
  product record R_Jd: U32 id 0x83ecc
  product record R_CgJ6E: U32 id 0x297d5
}
