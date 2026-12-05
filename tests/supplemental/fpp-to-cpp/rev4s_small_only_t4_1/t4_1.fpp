module template T(constant p: U32) {
  constant c = p + 0
  constant b = p + 1
  constant e = p + 2
  constant a = p + 3
  constant d = p + 4
  constant f = p + 5
  constant AaAa = p + 6
  constant h = p + 7
  constant BBBB = p + 8
  constant g = p + 9
  type Ty0 = U32
  type Ty1 = U32
  type Ty2 = U32
  type Ty3 = U32
  type Ty4 = U32
  type Ty5 = U32
  module Sub0 { constant q = 0 }
  module Sub1 { constant q = 1 }
  module Sub2 { constant q = 2 }
  module Sub3 { constant q = 3 }
  module Sub4 { constant q = 4 }
  module Sub5 { constant q = 5 }
}
type Ty0 = U8
type Ty3 = U8
type Ty4 = U8
expand T(constant 10)
expand T(constant 11)
