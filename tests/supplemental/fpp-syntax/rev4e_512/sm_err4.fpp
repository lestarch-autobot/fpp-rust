state machine SM { signal s: U32 signal t: string action a: U32 initial enter S state S { on t do { a } enter S  state T { } } }
