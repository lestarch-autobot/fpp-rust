module template T(type Ty) {
  state machine SM { action a: Ty
   signal s: Ty
   initial enter S
   state S { on s do { a } } }
  active component C { state machine instance m: SM }
}
expand T(type U8)
