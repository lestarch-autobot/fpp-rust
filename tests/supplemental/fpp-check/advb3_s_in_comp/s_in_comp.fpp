active component C {
  enum E { A, B }
  state machine M {
action a: E
signal s: E
guard g: C.E
initial enter S
state S {
on s if g do { a } enter S } }
  state machine instance m: M
  state machine instance m2: C.M
}
