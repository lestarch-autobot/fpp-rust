constant q1 = [ 1 , 2 ]
state machine SM {
 guard g
 initial enter BBBB0
 choice BBBB0 { if g enter BB3 else enter BBBB0 }
 choice n1 { if g enter BB3 else enter n2 }
 choice n2 { if g enter n1 else enter BBBB0 }
 choice BB3 { if g enter n2 else enter BBBB0 }
}
