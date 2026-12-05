constant a = 1
type T
type Al = U8
array A = [3] U8
struct S { x: U8 }
enum E { X, Y }
port P
interface I { sync input port p: P }
state machine SM
module M {
  constant a = 2
  module N { type T = U8
 enum E2 { Z } }
  passive component C {
    constant cc = 1
    type CT
    array CA = [2] U8
    struct CS { x: U8 }
    enum CE { Q }
    state machine CSM
    import I
  }
  instance c: C base id 0
  topology T { instance c }
}
module M { constant a2 = 3
 dictionary constant dc = 1
 dictionary type DT = U8 }
