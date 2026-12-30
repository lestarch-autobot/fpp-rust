module M {
  enum E { AA, BB } default BB
  constant c = E.AA
  module N { constant k = 1
 constant d = c }
  type T
 array A = [3] T
}
