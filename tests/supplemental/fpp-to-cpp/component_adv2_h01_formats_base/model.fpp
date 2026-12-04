module M {
  enum E : U8 { A = 1, B = 0xFF } default B
  struct S { x: U32 format "{x} %d %%", s: string size 8, e: E, a: [3] F32 format "{.2f}" }
  array A = [2] S
  type T
  @ Component with "quotes" \ backslash and ünïcödé 日本語
  @ second line */ comment close
  queued component Fmt {
    async command C0(a: string size 1, b: string, c: bool, d: F64, e: I64, s: S, arr: A) opcode 0x10 priority 0xFFFFFFFF assert
    sync command C1 @< trailing "anno"
    guarded command C2(
      @ pre anno
      e: E @< post anno
    ) opcode 0xFFFFFFFF
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    telemetry port tlmOut
    time get port timeGetOut
    param get port prmGetOut
    param set port prmSetOut
    event E0(a: U8, b: I8, c: U64, d: I64, e: F32, f: F64, g: bool, h: string size 2, i: E, j: S, k: A) severity activity high id 0x7FFFFFFF format "{} {x} {d} {o} {e} {.1f} {} {} {} {} {} {{}} 100%% \"q\" \\ \n\t ü"
    event E1 severity fatal format "" throttle 1
    event E2(a: U32) severity warning high format "{c}" throttle 0xFFFF
    event E3(x: F64) severity warning low format "{.10e} "
    event E4 severity diagnostic format "%s %d %"
    event E5 severity command format "{{{{}}"
    event E6 severity activity low format "}}"
    telemetry T0: string size 1 id 0xFFFFFFFF update on change format "{} \"%\""
    telemetry T1: F64 format "{.3g} V" low { red -1.5e300, orange -2, yellow -0.0 } high { yellow 1, orange 2e3, red 3.0E-5 }
    telemetry T2: I8 low { red -128 } high { red 127 }
    telemetry T3: A
    telemetry T4: U8 update always
    telemetry T5: E
    telemetry T6: bool
    param P0: string size 1 default "\"" id 0xFFFFFFFF set opcode 0x100 save opcode 0x101
    param P1: F64 default -1.0e-300
    param P2: U64 default 0xFFFFFFFFFFFFFFFF
    param P3: I64 default -9223372036854775808
    param P4: S default { x = 1, s = "a\\b\n", e = E.A, a = -2.5e2 }
    param P5: A
    param P6: E default E.A
    param P7: bool default true
    param P8: F32 default 16777217
    param P9: string default "日本語 \t ü"
    external param P10: A
    external param P11: U8 default 1 + 2 * 3 - (4 / 2)
  }
}
