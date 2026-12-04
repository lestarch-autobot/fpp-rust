type BaseIdType = U32
type FwChanIdType = BaseIdType
type FwDpIdType = BaseIdType
type FwDpPriorityType = BaseIdType
type FwEventIdType = BaseIdType
type FwOpcodeType = BaseIdType
type FwPacketDescriptorType = BaseIdType
type FwTlmPacketizeIdType = U16
type FwSizeType = BaseIdType
type FwSizeStoreType = U16
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
module Fw { enum DpState: U8 { UNTRANSMITTED, PARTIAL, TRANSMITTED } default UNTRANSMITTED }
module Fw { module DpCfg { enum ProcType: U8 { PROC_TYPE_ZERO = 0x01, PROC_TYPE_ONE = 0x02, PROC_TYPE_TWO = 0x04 } } }
constant FW_FIXED_LENGTH_STRING_SIZE = 40
module Fw { module DpCfg { constant CONTAINER_USER_DATA_SIZE = 100000 } }
deployment topology T {}
