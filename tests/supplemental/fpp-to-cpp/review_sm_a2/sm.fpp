state machine Ext
module M {
  state machine ExtM
  @ In module
  module N {
    type T
    @ SM in nested modules
    state machine Deep {
      action a: M.N.T
      guard g: T
      signal s: N.T
      signal t
      initial enter A
      state A {
        initial enter A
        state A {
          initial enter A
          state A {
            initial enter A
            state A {
              initial do { } enter C
              choice C { if g2 enter A else enter B }
              state A { on s if g do { a } enter B; on t enter B }
              state B { on s do { a }; on t enter A }
            }
          }
          state B { on t enter A }
          on t enter B
        }
      }
      guard g2
    }
  }
  state machine Minimal { initial enter S; state S }
  state machine OnlyChoice {
    guard g
    initial enter C
    choice C { if g enter S else enter T }
    state S
    state T
  }
}
active component Comp {
  @ SM in component
  state machine CSM {
    action a
    signal s
    initial do { a } enter S
    state S { on s do { a } enter S }
  }
  state machine instance csm: CSM
}
module M { passive component C2 { state machine X { initial enter Y; state Y { initial enter Y; state Y } } } }
