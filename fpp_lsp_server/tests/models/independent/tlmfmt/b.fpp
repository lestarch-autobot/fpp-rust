module B { state machine S { action a
 guard g
 signal s
 initial enter X
 state X { on s if gx do { a } enter X } } }
