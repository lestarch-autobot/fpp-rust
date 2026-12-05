module template T(constant k: U32) {
  state machine S {
    state A
    state A
    initial enter A
  }
  enum State { X }
  constant y = S.State.B
}
expand T(constant 1)
