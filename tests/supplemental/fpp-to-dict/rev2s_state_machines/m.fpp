type Q
state machine SM { signal s
 initial enter BB
  state BB { on s enter C1
 initial enter Aa
    state Aa { on s enter AaBB }
    state AaBB { on s enter Aa
 initial enter X
 state X } }
  state Aa { on s enter C1 }
  state C1 { on s enter C2 }
  state C2 { on s enter C3 }
  state C3 { on s enter C4 }
  state C4 { on s enter Aa }
}
module M { state machine SM2 { initial enter S
 state S } }
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  event port eventOut
  text event port textEventOut
  telemetry t1: SM.State
  telemetry t2: M.SM2.State
  event e(a: SM.State, b: M.SM2.State) severity activity low format "{} {}"
}
instance c: C base id 0x100
deployment topology T { instance c }
