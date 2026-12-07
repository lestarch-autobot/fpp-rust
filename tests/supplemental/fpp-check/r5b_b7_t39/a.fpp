module template T(constant a: U32) { state machine SM { initial enter S
 state S { on s if g enter S }
 signal s: U32
 guard g
 constant k = a } }
module M { expand T(constant 1) }
