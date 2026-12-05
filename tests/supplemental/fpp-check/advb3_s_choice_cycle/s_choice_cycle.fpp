state machine M {
guard g
initial enter S
state S
 choice C { if g enter D else enter S }
 choice D { if g enter C else enter S }
}
