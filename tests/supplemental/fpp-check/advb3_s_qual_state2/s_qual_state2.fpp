state machine M {
signal s
initial enter S
state S {
initial enter T
state T {
on s enter U.T }
state U {
initial enter T
state T } } }
