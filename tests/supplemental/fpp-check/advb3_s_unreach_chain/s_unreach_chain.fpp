state machine M {
signal s
initial enter S
state S
state T {
on s enter U }
state U {
on s enter T } }
