state machine SM { initial enter T
 signal s
 state S { on s enter T }
 state T { on s enter S } }
