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
#UNCONN
port P
passive component A {
  sync input port p_CoQGmpBp88: [5] P
  sync input port p_dGAhfNj8: [2] P
  sync input port p_vxJrXp: [5] P
  output port p_Fd7N: [5] P
  sync input port p_mxDOga9: P
  sync input port p_txZgDGal: [5] P
  output port p_SoS: P
  output port p_ZfUvybl: [5] P
  output port p_SgukgTMFDq: [2] P
  sync input port p_zgbuPI8hBJG: [5] P
  output port p_k3hEv1VFLrS: [2] P
  output port p__oW8S8JS: [2] P
  output port p_Yf2HU1v: [2] P
  output port p_lzVNZ5S1h9: [2] P
  output port p_JRfeAy: [5] P
  sync input port p_DHI4: [5] P
  sync input port p_o_9ot_w: [5] P
  sync input port p_3w: P
  sync input port p_r: P
  sync input port p_NzImfA_CcR: [2] P
  sync input port p_MftsPh: [2] P
  output port p_INc5WUGK: [5] P
  sync input port p_JHoBau7n8p: [5] P
  sync input port p_KuuWWqXTvMy: P
  output port p_s2l: P
  output port p_uiHipke: [5] P
  sync input port p_PZHBsEXGk: [5] P
  output port p_wmee: P
  output port p_e7mCTUGJW: [5] P
  sync input port p_fu3a: [2] P
  sync input port p_fpyE_m: [2] P
  sync input port p_3h5SGpYn9Gl: [5] P
  output port p_cZiE4_7P: [2] P
}
instance a0: A base id 0x100
topology T_3iV5L { instance a0 }
instance a1: A base id 0x200
topology T_so6WWS { instance a1 }
