@ a form feed  and a vertical tab  here
module M { constant a = 1 }
module template T(constant k: U32) {
  @ another  one
  include "a.inc"
}
module Z {
  expand T(constant 1)
}
