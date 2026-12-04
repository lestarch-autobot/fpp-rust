include "inc.fppi"
constant m = a + missing
module M {
  array A = [3] T
  active component D {
    async input port pIn: P
    guarded input port gIn: P
  }
  state machine S
  enum E { X, Y }
  struct St { x: U32 }
}
topology Top { instance c }
