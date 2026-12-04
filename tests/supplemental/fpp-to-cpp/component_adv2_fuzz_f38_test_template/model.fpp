module FzM {
  constant K0 = 7
  constant K1 = K0 + 1
  enum En : I8 { A = 1, B = 2, C = 5 } default B
  enum En2 { X, Y }
  array ArU = [3] U16
  array ArE = [2] En
  array ArS = [2] string size 5
  array ArF = [K0] F64 format "{.2f}"
  struct St { a: I16, b: string size 5, c: En, d: [2] U8, e: ArU }
  struct St2 { s: St, t: ArE }
  type Ab
  type TU = U32
  type TS = string size 9
  type TSt = St
  type TE = En
  type TT = TU
  type TF = F32
  type TAb = Ab
  type TArU = ArU
  port P0(p0: TSt, p1: TU)
  @ plain
  port P1(p0: I16)
  port P2(p0: U16, ref p1: I32, p2: F32, p3: I16, ref p4: TArU) -> En
  @ %d %s {} {{
  port P3(p0: ArF, ref p1: ArF, p2: bool)
  port P4 -> string size 3
  port P5(p0: U16, p1: TE) @<   leading spaces
  state machine MSM { signal s; initial enter S; state S { on s enter S } }
  state machine MExt
  passive component C0 {
    guarded input port i0: [K0] serial @< */ comment end
    @ 
    output port o1: [K0] P4
    time get port timeGetOut
    event port eventOut
    text event port textEventOut
    event EV0(p0: F32, p1: I8) severity diagnostic id 0x100 format "{{{}x{c}é"
    @   leading spaces
    event EV1 severity fatal format "%d"
    telemetry port tlmOut
    telemetry CH0: ArS format "a\\b{}x"
    @ with "quotes" and \ backslash
    @ */ comment end
    telemetry CH1: F32
    telemetry CH2: U64 update always
    telemetry CH3: TS id 134 + 0 update always format "é{}a\\b"
    telemetry CH4: TF id 140 update on change
    telemetry CH5: TF
  }
  port P0x
}
