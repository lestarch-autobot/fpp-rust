@ Types used by the adversarial components
module Adv {

  constant N = 3
  constant STR = 2 * 8

  enum E : U8 { A = 1, B = 7 } default B
  array Arr = [N] U32
  array ArrStr = [2] string size STR
  struct S { x: U32, y: string size 12, z: [2] F64, e: E } default { x = 5 }
  type Abs
  type AliasU = U16
  type AliasAlias = AliasU
  type AliasStr = string size 7
  type AliasAbs = Abs
  type AliasArr = Arr
  type AliasE = E
  type AliasS = S

  @ Port with all kinds of params
  @ second line
  port P(
    a: U8 @< post a
    ref b: U32
    c: string
    d: string size STR
    ref e: string size 3
    f: E
    ref g: Arr
    h: S
    i: Abs
    j: AliasU
    k: AliasAlias
    l: AliasStr
    m: AliasAbs
    n: AliasArr
    o: AliasE
    p: AliasS
    q: bool
    r: F32
    s: I64
    t: ArrStr
  )
  port PRetU -> U32
  port PRetE(x: U8) -> E
  port PRetAlias(x: AliasStr) -> AliasU
  port PRetBool -> bool
  port PRetAbs -> Abs
  port PRetAliasE -> AliasE
  port PRetS -> S
  port PRetStr -> string
  port PRetStr2 -> string size 5
  port PRetAliasStr -> AliasStr
  port PNone

  @ Kitchen sink active component
  @ with a multi-line annotation: */ " \ %s {x}
  active component Sink {

    # Types inside the component
    enum CE { X, Y }
    array CA = [2] CE
    struct CS { a: CA }
    type CT = CE
    type CAbs
    constant CC = 4

    # ---- general ports
    @ async typed
    async input port asyncP: [N] P priority 10 drop
    async input port asyncP2: P assert
    async input port asyncP3: [CC] P priority N + 1 block
    async input port asyncHook: P hook
    async input port asyncNone: PNone
    async input port asyncNoneHook: [2] PNone priority 1 hook
    sync input port syncP: [2] P
    guarded input port guardedP: P
    sync input port syncRetU: PRetU
    guarded input port guardedRetE: [N] PRetE
    sync input port syncRetAlias: PRetAlias
    sync input port syncRetBool: PRetBool
    sync input port syncRetAbs: PRetAbs
    guarded input port syncRetAliasE: PRetAliasE
    sync input port syncRetS: PRetS
    sync input port syncRetStr: PRetStr
    sync input port syncRetStr2: PRetStr2
    sync input port syncRetAliasStr: PRetAliasStr
    sync input port syncNone: PNone
    guarded input port guardedNone: PNone
    async input port serialAsync: [2] serial priority 3 drop
    async input port serialAsyncHook: serial hook
    async input port serialAsyncBlock: serial block
    sync input port serialSync: serial
    guarded input port serialGuarded: [N] serial
    output port outP: [N] P
    output port outRetU: PRetU
    output port outRetE: [2] PRetE
    output port outRetAlias: PRetAlias
    output port outRetAbs: PRetAbs
    output port outRetS: PRetS
    output port outRetStr: PRetStr
    output port outRetStr2: PRetStr2
    output port outRetAliasStr: PRetAliasStr
    output port outNone: [5] PNone
    output port outSerial: [N] serial
    match outP with asyncP

    # ---- special ports
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    telemetry port tlmOut
    time get port timeGetOut
    param get port prmGetOut
    param set port prmSetOut
    product get port productGetOut
    product request port productRequestOut
    async product recv port productRecvIn priority 9 hook
    product send port productSendOut

    # ---- internal ports
    internal port ipNone
    internal port ipTyped(a: U32, b: F32, c: bool, d: string size 4, e: E, f: Arr, g: S, h: AliasStr, i: CE, j: CS) priority 5 drop
    internal port ipHook(x: Abs) hook
    internal port ipAssert(x: AliasAbs) priority 0x10 assert
    internal port ipBlock(s1: string, s2: string size STR) block

    # ---- commands
    async command C_NONE
    async command C_PRI priority 7
    async command C_DROP(a: U32) opcode 0x10 priority 2 drop
    async command C_HOOK(a: string size 9, b: E) hook
    async command C_BLOCK(a: Arr, b: S, c: AliasU, d: AliasStr, e: CE, f: CA, g: CS, h: bool, i: F64) block
    sync command C_SYNC(a: I8, b: I16, c: I32, d: I64, e: U8, f: U16, g: U32, h: U64, i: F32, j: F64, k: bool, l: string) opcode 0x20
    guarded command C_GUARDED(@ pre a
       a: string size 1 @< post a
    )
    sync command C_STR(a: string, b: string size STR, c: AliasStr)

    # ---- events
    event E_NONE severity activity high format "no args"
    event E_ALL(a: U32, b: F32, c: bool, d: string size 4, e: E, f: Arr, g: S, h: AliasStr, i: CE, j: CS, k: I64, l: F64, m: AliasU) \
      severity activity low id 0x10 format "{} {} {} {} {} {} {} {} {} {} {} {} {}"
    event E_FMT(a: U32, b: F32, c: U8, d: I16, e: F64, f: U64) severity command \
      format "{x} {.3f} {c} {d} {e} {o} 100%% {{}} \"q\" \\ %d %s"
    event E_FMT2(a: F32, b: F64, c: F32, d: U8) severity diagnostic format "{g} {.10e} {.0f} {x}"
    event E_FATAL severity fatal format "fatal"
    event E_FATAL_ARG(a: string) severity fatal format "fatal {}" throttle 2
    event E_WH(a: E) severity warning high format "e={}" throttle 10
    event E_WL(a: string size 100, b: string size 1) severity warning low format "{}{}" throttle 1
    event E_TMO(a: U8) severity warning low format "{}" throttle 3 every {seconds = 10}
    event E_TMO2 severity activity high format "x" throttle N every {seconds = 1, useconds = 500000}
    event E_TMO3 severity fatal format "x" throttle 255 every {useconds = 1}

    # ---- telemetry
    telemetry T_U32: U32
    telemetry T_STR: string size 20 update on change
    telemetry T_STR2: string
    telemetry T_E: E id 0x30 update always format "{}"
    telemetry T_ARR: Arr update on change
    telemetry T_S: S
    telemetry T_F: F64 format "{.2f} units" low { red -1, orange 2, yellow 3 } high { yellow 10, orange 11, red 12 }
    telemetry T_B: bool update on change
    telemetry T_ALIAS: AliasU update on change
    telemetry T_ALIASSTR: AliasStr update on change
    telemetry T_CE: CE
    telemetry T_CS: CS update on change
    telemetry T_I64: I64 update on change

    # ---- params
    param P_U32: U32
    param P_DEF: U32 default 1 + 2 id 0x40 set opcode 0x80 save opcode 0x81
    param P_STR: string size 6 default "abc"
    param P_STR2: string default "\"q\" \\ é ☃"
    param P_E: E default E.A
    param P_ARR: Arr default [1, 2, 3]
    param P_S: S default { x = 1, y = "why", z = 1.5, e = E.B }
    param P_F: F64 default -1.0e-3
    param P_B: bool default true
    param P_ALIAS: AliasAlias default 0xFFFF
    param P_ALIASSTR: AliasStr
    param P_CE: CE default CE.Y
    param P_CS: CS
    external param P_EXT: U8 default 3
    external param P_EXT_STR: string size 4
    external param P_EXT_S: S
    param P_I64: I64 default -9223372036854775807
    param P_U64: U64 default 18446744073709551615
    param P_F32: F32 default 3.4028235e38

    # ---- data products
    product container CNT1
    product container CNT2 id 0x100 default priority 3
    product container CNT3 default priority N * 2
    product record R_U32: U32
    product record R_ARR: U8 array id 0x200
    product record R_S: S
    product record R_SARR: S array
    product record R_STR: string size 8
    product record R_STRARR: string array
    product record R_E: E
    product record R_EARR: E array
    product record R_ALIAS: AliasU array
    product record R_ALIASSTR: AliasStr
    product record R_CS: CS array
    product record R_ARRARR: Arr array
    product record R_BOOL: bool array
    product record R_F64: F64

    # ---- state machines
    state machine SM {
      action a1
      action a2: U32
      action a3: S
      guard g1
      guard g2: U32
      signal s1
      signal s2: U32
      signal s3: S
      signal s4: string size 4
      signal s5: CE
      initial do { a1 } enter ST1
      state ST1 {
        on s1 if g1 do { a1 } enter ST2
        on s2 if g2 do { a2 } enter CH
        on s3 do { a3 }
        on s4 enter ST2
        on s5 enter ST2
      }
      choice CH { if g1 enter ST1 else enter ST2 }
      state ST2 {
        initial enter SUB
        state SUB { on s1 enter ST1 }
      }
    }
    state machine ExtSM
    state machine instance sm1: SM
    state machine instance sm2: SM priority 4 drop
    state machine instance sm3: SM hook
    state machine instance sm4: SM priority 1 block
    state machine instance ext1: ExtSM
    state machine instance ext2: ExtSM priority 2 assert
    state machine instance ext3: ExtSM hook
  }
}
