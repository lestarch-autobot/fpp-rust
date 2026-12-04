module FzM {
  constant K0 = 7
  constant K1 = K0 + 1
  enum En : I8 { A = 1, B = 2, C = 5 } default A
  enum En2 { X, Y }
  array ArU = [3] I32
  array ArE = [2] En
  array ArS = [2] string size 4
  array ArF = [K0] F32
  struct St { a: I8, b: string size 5, c: En, d: [2] U16, e: ArU }
  struct St2 { s: St, t: ArE }
  type Ab
  type TU = U8
  type TS = string size 9
  type TSt = St
  type TE = En
  type TT = TU
  type TF = F32
  type TAb = Ab
  type TArU = ArU
  port P0(p0: string size K1, ref p1: TArU, ref p2: TAb)
  port P1(p0: TT, p1: TSt, ref p2: I8, p3: TE)
  port P2(p0: St2) -> F32
  state machine MSM { signal s; initial enter S; state S { on s enter S } }
  state machine MExt
  active component C0 {
    time get port timeGetOut
    event port eventOut
    text event port textEventOut
    event EV0(p0: TF, p1: I8, p2: En2) severity warning high format "x{.12g}a\\b{d}{}}}" throttle 2 every {useconds = 5}
    event EV1(p0: En2, p1: I16, p2: TU, p3: string) severity command format " {}%%{}{o}{{{}a\\b" throttle 2
    @ with "quotes" and \ backslash
    @ 
    event EV2 severity fatal format "100%" @< */ comment end
    telemetry port tlmOut
    telemetry CH0: F64
    telemetry CH1: ArS update always
    telemetry CH2: U64 update on change
    telemetry CH3: string size 0x20
    @ with "quotes" and \ backslash
    telemetry CH4: TArU update always
    @ %d %s {} {{
    telemetry CH5: string size 3 id 154 + 0 update on change @< 
    async input port fallback: P0x
  }
  port P0x
}
