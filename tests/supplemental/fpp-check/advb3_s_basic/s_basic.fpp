state machine M {
  action a
  action b: U32
  guard g
  guard h: U32
  signal s
  signal t: U32
  initial do { a } enter S
  state S {
    initial enter T
    state T {
on t if h do { b } enter U }
    state U {
entry do { a }
exit do { a }
on s enter J }
    choice J { if g do { a } enter T else enter U }
    on s if g do { a }
  }
}
