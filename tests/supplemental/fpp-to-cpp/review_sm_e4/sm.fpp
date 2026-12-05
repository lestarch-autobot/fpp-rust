# enum State defined by the user inside/outside, type named State used by signals
enum State { A, B }
module M {
  enum State { C }
  state machine SM {
    signal s: State
    signal t: M.State
    action a: State
    guard g: State
    initial enter X
    state X { on s if g do { a } enter X
      on t do { a } }
  }
}
