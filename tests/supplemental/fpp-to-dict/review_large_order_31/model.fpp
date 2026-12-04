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
constant FW_FIXED_LENGTH_STRING_SIZE = 256
dictionary enum E14: U64 { X = 30, Y = 106 }
dictionary constant C9_a = "/Z& \\é/aa "
dictionary array A4 = [1] F32
dictionary struct S2 { a: string, b: [1] F64 }
dictionary struct S1 { a: U8, b: [1] F64 }
dictionary constant C8_Q = "Zé Z \"é'\\<"
dictionary constant C16_x9 = 0x3FD2EDF8BBD90337
dictionary constant C3_B = ""
dictionary type T5 = U8
dictionary enum E11: U8 { X = 33, Y = 115 }
dictionary constant C6_Q = 30
dictionary constant C14_a = 14478931742321168947
dictionary constant C28_B = "😀é\\a "
dictionary constant C17_x9 = false
dictionary constant C24_Q = 4.20639202861826e+18
dictionary array A15 = [3] bool
dictionary constant C15_B = 723971460510092.2
dictionary struct S18 { a: U8, b: [1] F64 }
dictionary constant C10_a = false
dictionary type T21 = bool
dictionary constant C27_x9 = true
dictionary struct S7 { a: U8, b: [3] F64 }
dictionary array A22 = [4] bool
dictionary constant C26_x9 = 65
dictionary constant C19_a = 4.9e-324
dictionary type T6 = U8
module Fw { module DpCfg { constant CONTAINER_USER_DATA_SIZE = 32 } }
dictionary constant C25_x9 = 78
dictionary constant C4_a = -947.0611281390968
dictionary constant C5_a = 167
dictionary struct S13 { a: F32, b: [3] F64 }
dictionary constant C13_Q = "😀'ZZ\"é Z{/&"
dictionary constant C20_x9 = 15695455326932956960
dictionary array A20 = [3] U8
dictionary constant C1_B = 4.060346953269683e-19
dictionary constant C0_a = -7.1804221653530760e-230
dictionary struct S3 { a: U8, b: [2] F64 }
dictionary type T12 = bool
dictionary constant C7_a = 7908834898377592563
dictionary type T8 = bool
dictionary enum E16: U8 { X = 12, Y = 107 }
dictionary constant C11_a = 5762293655416047519
dictionary struct S9 { a: string, b: [2] F64 }
dictionary constant C22_a = 94
dictionary struct S0 { a: F32, b: [3] F64 }
dictionary enum E19: U64 { X = 91, Y = 118 }
dictionary array A17 = [3] bool
dictionary constant C23_x9 = 73
dictionary constant C12_x9 = 0xE4CA761A655EE919
dictionary constant C18_Q = 42
dictionary constant C21_Q = 0x6AA0D4C4EFB1BBF1
dictionary constant C2_Q = -758.6165569127598
dictionary type T10 = bool
deployment topology T {}
