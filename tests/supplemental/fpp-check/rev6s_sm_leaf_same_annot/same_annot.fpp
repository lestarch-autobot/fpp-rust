state machine M {
  signal s
  initial enter A_B
  @ same
  state A_B { on s enter A }
  state A {
    initial enter B
    @ same
    state B
  }
}
