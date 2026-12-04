@ Types, constants and state machines defined inside a component, used by its members
module M {
  active component Inner {
    constant K = 2
    enum E { X, Y }
    array A = [K] E
    struct S { a: A, s: string size K }
    type T = S
    type Abs
    state machine SM { action a: A
      action b
      guard g: A
      guard h
      signal s: A
      signal t
      initial do { b } enter ST
      state ST { on s if g do { a } enter ST
        on t do { b } enter J
        choice J { if h enter ST else do { b } enter ST } } }
    state machine instance sm1: SM priority K drop
    state machine instance sm2: SM
    state machine instance sm3: M.Inner.SM hook
    async input port p: [K] P2
    sync input port q: P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    time get port timeGetOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    async command C(a: A, s: S, t: T, e: E, str: string size K)
    event Ev(a: A, s: S, t: T, e: E, str: string size K) severity fatal format "{} {} {} {} {}"
    telemetry Tl: T
    telemetry Te: E
    param Pa: T
    external param Pe: A
    internal port ip(a: A, s: S, t: T, e: E, abs: Abs)
  }
  port P2(a: Inner.A, s: Inner.S, ref t: Inner.T, e: Inner.E, abs: Inner.Abs)
  port P(a: Inner.A, s: Inner.S, ref t: Inner.T, e: Inner.E, abs: Inner.Abs) -> Inner.T
}
