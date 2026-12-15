module W0 {
state machine M {
  initial enter S
  state S {
    initial enter S
    state T
  }
}

}
module W1 {
state machine M {
  initial enter S
  state S { on s enter S }
}

}
