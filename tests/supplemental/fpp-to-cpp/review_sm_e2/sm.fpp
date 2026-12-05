# names that collide with generated identifiers
state machine State {
  action State
  guard State
  signal State
  signal Signal
  signal __FPRIME_AC_INITIAL_TRANSITION
  action init
  action getState
  guard m_state
  initial do { State, init, getState } enter State
  state State {
    on State if State do { State } enter State.Signal
    on Signal if m_state enter State
    on __FPRIME_AC_INITIAL_TRANSITION enter C
    initial enter Signal
    state Signal
    choice C { if State enter Signal else enter State }
  }
}
