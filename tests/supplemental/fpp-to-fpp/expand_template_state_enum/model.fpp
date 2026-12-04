module template T(constant c: U32) {
  state machine M {
    state S { state T }
    state U
    initial enter U
  }
}
state machine N {
  state S
  initial enter S
}
expand T(constant 1)
