state machine M {
signal s
initial enter S
state S {
initial enter T
on s enter S
state T {
on s enter S } } }
