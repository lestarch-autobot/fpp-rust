# no signals, no actions, single state; and only-initial with choice
state machine One { initial enter S
  state S }
state machine OnlyChoice {
  guard g
  initial enter C
  choice C { if g enter A else enter C2 }
  choice C2 { if g enter B else enter A }
  state A
  state B
}
module M { module N { state machine Ext
  state machine Int { initial enter S
  state S } } }
state machine TopExt
