module template T(constant p: U32) {
  constant d = p + 0
  constant BBBB = p + 1
  constant c = p + 2
  constant AaAa = p + 3
  constant e = p + 4
  constant h = p + 5
  constant a = p + 6
  constant g = p + 7
  constant f = p + 8
  constant b = p + 9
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
constant BBBB = 0
constant d = 0
type Ty5 = U8
module Sub4 { constant q = 1 }
module Sub5 { constant q = 1 }
module Sub3 { constant q = 1 }
expand T(constant 10)
expand T(constant 11)
