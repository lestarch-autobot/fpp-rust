state machine S {
  action a
  guard g
  signal s
  signal
  initial enter A
  state A {
    on s if g do { a } enter B
    on s enter
  }
  state B {
    state {
    }
    initial enter
  }
  state {
    on s enter A
  }
  choice {
    if g enter A else enter B
  }
}
passive component C {
  state machine instance : S
  state machine instance m: 
}
