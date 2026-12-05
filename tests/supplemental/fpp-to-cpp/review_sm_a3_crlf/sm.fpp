@ Names that could collide with generated identifiers
state machine Collide {
  action action_a
  action enter_
  guard guard_g
  guard state_
  signal Signal
  signal State
  signal __FPRIME_AC_INITIAL_TRANSITION2
  signal sendSignal
  signal m_state
  initial do { enter_ } enter State
  state State {
    initial enter State
    entry do { action_a }
    state State { on Signal if state_ enter Signal; on State if guard_g do { enter_, action_a } }
    state Signal { on sendSignal enter State; on m_state enter Signal }
    state S_T { on Signal enter State_State }
    on sendSignal enter S_T
  }
  state State_State { on Signal enter State_S }
  state State_S { initial enter T; state T }
}
state machine Unicode {
  @ Annotation with "quotes" and \ backslash and /* comment */ and ünïcødé 日本語
  action a @< post */ annotation
  signal s
  initial enter S
  @ multi
  @ line
  @
  @ with blank
  state S { on s do { a } }
}
