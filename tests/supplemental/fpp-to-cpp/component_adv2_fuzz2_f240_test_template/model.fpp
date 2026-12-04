module FzM {
  constant K0 = 7
  constant K1 = K0 + 1
  enum En : U64 { A = 1, B = 2, C = 5 } default A
  enum En2 { X, Y }
  array ArU = [3] U8
  array ArE = [2] En
  array ArS = [2] string size 21
  array ArF = [K0] F32 format "{.2f}"
  struct St { a: U8, b: string size 5, c: En, d: [2] I16, e: ArU }
  struct St2 { s: St, t: ArE }
  type Ab
  type TU = U16
  type TS = string size 9
  type TSt = St
  type TE = En
  type TT = TU
  type TF = F32
  type TAb = Ab
  type TArU = ArU
  port P0
  port P1(p0: bool, p1: ArS, ref p2: U8, p3: string)
  @ plain
  port P2(p0: TU, ref p1: TAb, p2: bool, p3: U32, p4: En2)
  state machine MSM { signal s; initial enter S; state S { on s enter S } }
  state machine MExt
  passive component C0 {
    enum CE { P, Q }
    struct CS { x: CE, y: [2] U8 }
    array CA = [2] CS
    type CT = CA
    constant CK = 3
    @ 
    @ trailing   
    sync input port i0: [2] P0
    output port o1: [K0] P2
    output port o2: [1] P1
    guarded input port i3: P2
    @ unicode é ☃ 𝄞
    @ with "quotes" and \ backslash
    guarded input port i4: [K0] P0
    time get port timeGetOut
    telemetry port tlmOut
    telemetry CH0: I16 update always low { yellow 1 } high { red 100 }
    telemetry CH1: TU update on change @< plain
  }
  port P0x
}
