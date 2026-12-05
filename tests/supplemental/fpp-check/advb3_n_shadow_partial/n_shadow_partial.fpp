module A { constant x = 1 }
module B {
  module A { constant y = 2 }
  constant z = A.x
}
