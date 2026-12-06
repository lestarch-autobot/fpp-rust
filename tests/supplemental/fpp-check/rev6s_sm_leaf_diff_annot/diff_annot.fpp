state machine M {
  initial enter A_B
  @ first
  state A_B
  state A {
    initial enter B
    @ second
    state B
  }
}
