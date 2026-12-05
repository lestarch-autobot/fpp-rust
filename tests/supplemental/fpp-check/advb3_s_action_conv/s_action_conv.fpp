state machine M {
action a: F64
action b: U8
action c
signal s: U16
initial enter S
state S {
on s do { a, c } enter S }
state T {
on s do { b } } }
