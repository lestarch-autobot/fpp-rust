module template T(constant c: U32) {
  constant d = c
  constant é = "é" + c
}
module M { expand T(constant 3) }
