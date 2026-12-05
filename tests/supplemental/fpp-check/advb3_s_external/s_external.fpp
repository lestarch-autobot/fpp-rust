state machine M
state machine N
active component C {
  state machine instance m: M
  state machine instance n: N priority 3 drop
  state machine instance m2: M hook
}
