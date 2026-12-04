constant pad = [1,2]

module template T(constant p: U32) {
  enum k31 { A }
  enum k24 { A }
  constant k1 = 1
  type k3
  enum k5 { A }
  port k12
  constant k29 = 1
  type k32
  port k22
  port k9
  constant k6 = 1
  constant k10 = 1
  constant k15 = 1
  port k20
  enum k17 { A }
  port k2
  constant k25 = 1
  port k27
  type k11
  constant k0 = 1
  constant k30 = 1
  constant k8 = 1
  port k23
  port k21
  type k18
  enum k16 { A }
  constant k13 = 1
  constant k14 = 1
  type k7
  port k28
  enum k26 { A }
  enum k19 { A }
  constant k4 = 1
}
expand T(constant 10)
port k2
array k31 = [2] U32
port k22
type k11
port k28
constant k14 = 2
array k26 = [2] U32
array k16 = [2] U32
constant k1 = 2
array k24 = [2] U32
port k9
port k20
port k23
array k17 = [2] U32
array k5 = [2] U32
constant k13 = 2
type k7
type k32
constant k10 = 2
port k27
type k3
port k21
constant k15 = 2
constant k6 = 2
constant k0 = 2
constant k8 = 2
constant k29 = 2
constant k25 = 2
constant k30 = 2
array k19 = [2] U32
port k12
constant k4 = 2
type k18
