state machine M { action a
 signal s
 state S { exit do { a }
 exit do { a }
 state U { on s enter T }
 initial enter U }
 state T
 initial enter S }
