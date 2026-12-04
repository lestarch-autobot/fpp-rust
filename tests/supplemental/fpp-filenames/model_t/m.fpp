constant c = 0
type Alias = U32
type Abs
array A = [3] U32
enum E { X, Y }
struct S { x: U32 }
port P
state machine SM { initial enter S; state S }
state machine External
interface I { sync input port pIn: P }
module M {
  active component C {
    async input port pIn: P
    state machine instance sm: SM
    state machine Inner { initial enter S; state S }
  }
  passive component D { sync input port pIn: P }
  instance d: D base id 0x100
  topology T { instance d }
  deployment topology Dep { instance d }
}
