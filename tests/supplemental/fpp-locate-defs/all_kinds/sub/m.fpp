constant c = 0
dictionary constant dc = 1
type Alias = U32
dictionary type DAlias = U32
type Abs
array A = [3] U32
dictionary array DA = [3] U32
enum E { X, Y }
struct S { x: U32 }
port P
state machine SM { initial enter S; state S }
interface I { sync input port pIn: P }
module $module {
  active component C {
    async input port pIn: P
    constant inner = 1
    enum CE { X }
    state machine Inner { initial enter S; state S }
  }
  instance $instance: C base id 0x100 queue size 10 stack size 1024 priority 1
  topology T { instance $instance }
  module N { constant deep = 2 }
}
