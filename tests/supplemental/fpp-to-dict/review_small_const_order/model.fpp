type FwChanIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwEventIdType = U32
type FwOpcodeType = U32
type FwPacketDescriptorType = U32
type FwTlmPacketizeIdType = U16
type FwSizeType = U32
type FwSizeStoreType = U16
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
module Fw { enum DpState: U8 { UNTRANSMITTED, PARTIAL, TRANSMITTED } default UNTRANSMITTED }
module Fw { module DpCfg { enum ProcType: U8 { PROC_TYPE_ZERO = 0x01, PROC_TYPE_ONE = 0x02, PROC_TYPE_TWO = 0x04 } } }
module Fw { module DpCfg { constant CONTAINER_USER_DATA_SIZE = 32 } }
constant FW_FIXED_LENGTH_STRING_SIZE = 256
deployment topology T {}
