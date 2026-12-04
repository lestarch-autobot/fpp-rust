constant pad = [1,2]

module template T(constant p: U32) {
  port k1
  port k5
  port k4
  port k2
  type k0
  enum k6 { A }
  enum k7 { A }
  port k3
}
expand T(constant 10)
port k1
array k6 = [2] U32
port k4
port k2
type k0
array k7 = [2] U32
port k5
port k3
