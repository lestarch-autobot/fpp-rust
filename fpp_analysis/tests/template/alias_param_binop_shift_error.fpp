# The reference gives an arithmetic expression its common type, here the
# alias type A (`CheckExprTypes.exprBinopNode`), and requires the operands
# of a shift to have an integer or enum type, which an alias type is not
type A = U32
module template T(constant q: A) {
  constant d = (q + 1) << 1
  constant e = (q * q) >> 2
  constant f = (-q) >> 2
}
expand T(constant 3)
