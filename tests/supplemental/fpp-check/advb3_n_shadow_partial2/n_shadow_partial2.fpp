module A { module B { constant x = 1 } }
module C {
  module A { }
  constant z = A.B.x
}
