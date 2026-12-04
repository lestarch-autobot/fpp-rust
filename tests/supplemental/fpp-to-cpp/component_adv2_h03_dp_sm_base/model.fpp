constant FW_FIXED_LENGTH_STRING_SIZE = 256
type FwSizeStoreType = U16
module Fw { port DpRequest; port DpResponse; port DpSend; port DpGet -> U8; port Time; port Cmd; port CmdReg; port CmdResponse }
state machine Ext
state machine Top {
  action a; action b: U32; guard g; guard h: U32
  signal s; signal t: U32; signal u: M.St; signal v: string size 4
  initial do { a, a } enter C0
  choice C0 { if g do { a } enter A else do { a, a } enter B }
  state A {
    entry do { a }
    exit do { a, a }
    initial enter AA
    state AA { on s enter AB; on t if h do { b } enter C1; on v do { } }
    state AB { on s enter A; on u enter B; on t do { b, b } }
    choice C1 { if h do { b } enter AA else enter AB }
    on v enter B
  }
  state B { on s if g enter A; on t enter C2 }
  choice C2 { if h enter A.C1 else do { b } enter B }
}
module M {
  struct St { x: [2] U8 }
  active component Dp {
    product get port productGetOut
    product request port productRequestOut
    sync product recv port productRecvIn
    product send port productSendOut
    time get port timeGetOut
    product container C0 id 0xFFFFFFFF default priority 0xFFFFFFFF
    product container C1 default priority 0
    product container $record
    product record R0: U8 id 0xFFFFFFFF
    product record R1: St array
    product record R2: string size 2 array
    product record R3: string
    product record R4: F64 array id 0
    product record $container: St
    type Ext2
    state machine Inner { initial enter S; state S }
    state machine instance sm0: Top priority 1 assert
    state machine instance sm1: Top priority 2 block
    state machine instance sm2: Top drop
    state machine instance sm3: Top priority 3 hook
    state machine instance sm4: Inner
    state machine instance sm5: Ext priority 5
    state machine instance sm6: Ext hook
    state machine instance $state: M.Dp.Inner
  }
  queued component Q2 {
    state machine instance a: Top
    sync input port x: serial
    async input port y: serial priority 3 hook
    output port z: [4] serial
  }
}
