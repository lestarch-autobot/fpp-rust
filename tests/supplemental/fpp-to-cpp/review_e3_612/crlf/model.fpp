type FwSizeStoreType = U16
type FwSizeType = U64
type FwOpcodeType = U32
type FwEventIdType = U32
type FwChanIdType = U32
type FwPrmIdType = U32
type FwDpIdType = U32
type FwDpPriorityType = U32
type FwEnumStoreType = I32
type FwIndexType = I16
type FwSignedSizeType = I64
type FwPacketDescriptorType = U16
type FwTimeBaseStoreType = U16
type FwTimeContextStoreType = U8
type FwTlmPacketizeIdType = U16
type FwTraceIdType = U32
type FwAssertArgType = I32
type FwQueuePriorityType = I32
type FwTaskPriorityType = I32
type FwIdType = U32
constant FW_FIXED_LENGTH_STRING_SIZE = 256
module Fw { port Cmd; port CmdReg; port CmdResponse; port Log; port LogText; port Time; port Tlm; port PrmGet; port PrmSet
 enum CmdResponse { OK } ; enum ParamValid { VALID }; enum DeserialStatus { OK }; enum Enabled { DISABLED, ENABLED } }
module M {
  @ Annotation with unicode: é ü 日本語 😀
  enum E : U8 { A = 1, B = 2 } default B
  struct S { x: U32, y: [3] F64, z: string size 10, e: E } default { x = 1 }
  array A = [3] S
  type T
  constant c = 0x10 + 1000 * 2
  constant s = "tab\there \"q\" é"
  port P(a: U32, ref b: S, c: string size 5) -> E
  passive component C {
    sync input port pIn: [2] P
    output port pOut: [2] P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    sync command CMD(a: U32, s: string size 20) opcode 0x10
    event Ev(a: U32, e: E) severity warning high id 3 format "a {} e {}" throttle 5
    telemetry Ch: F32 id 1 update on change format "{.3f}" low { red -1, orange 0 } high { yellow 10 }
    param Prm: S default { x = 2 } id 0x20 set opcode 0x80 save opcode 0x81
    match pOut with pIn
  }
  instance c1: C base id 0x100
  instance c2: C base id 0x200
  topology Top {
    instance c1
    instance c2
    connections X { c1.pOut[0] -> c2.pIn
                    c2.pOut -> c1.pIn }
  }
}
