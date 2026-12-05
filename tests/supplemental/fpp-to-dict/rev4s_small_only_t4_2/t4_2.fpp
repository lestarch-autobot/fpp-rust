module template T(constant p: U32) {
  constant a = p + 0
  constant b = p + 1
  constant BBBB = p + 2
  constant c = p + 3
  constant AaAa = p + 4
  constant g = p + 5
  constant e = p + 6
  constant d = p + 7
  constant h = p + 8
  constant f = p + 9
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
constant c = 0
constant g = 0
constant BBBB = 0
constant AaAa = 0
type Ty4 = U8
type Ty3 = U8
module Sub0 { constant q = 1 }
module Sub5 { constant q = 1 }
expand T(constant 10)
