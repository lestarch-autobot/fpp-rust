
module template T(constant p: U32) {
  constant k0 = 1
  type k2
  constant k1 = 1
  type k4
  enum k3 { A }
}
expand T(constant 10)
array k3 = [2] U32
constant k0 = 2
type k4
type k2
constant k1 = 2
