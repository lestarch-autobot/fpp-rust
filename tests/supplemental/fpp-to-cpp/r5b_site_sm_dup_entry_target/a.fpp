state machine M { action a
 signal s
 state S { on s enter T }
 state T { entry do { a }
 entry do { a } }
 initial enter S }
