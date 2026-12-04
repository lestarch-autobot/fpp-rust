module FzM {
  constant K0 = 7
  constant K1 = K0 + 1
  enum En : U64 { A = 1, B = 2, C = 5 } default C
  enum En2 { X, Y }
  array ArU = [3] I16
  array ArE = [2] En
  array ArS = [2] string size 27
  array ArF = [K0] F64 format "{.2f}"
  struct St { a: U64, b: string size 5, c: En, d: [2] I32, e: ArU }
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
  port P0(p0: ArS)
  port P1(p0: U64, p1: ArE, p2: U64, p3: TSt)
  @ unicode é ☃ 𝄞
  port P2(ref p0: string size 3, p1: TAb)
  port P3(p0: U16, p1: string size 3, p2: En2, p3: St, ref p4: TF)
  state machine MSM { signal s; initial enter S; state S { on s enter S } }
  state machine MExt
  queued component C0 {
    guarded input port i0: [K0 - 5] serial
    @ 
    @ 
    sync input port i1: P2
    async input port i2: P3 priority K0 assert
    @ unicode é ☃ 𝄞
    internal port ip0
  }
  port P0x
}
