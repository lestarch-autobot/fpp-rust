instance c0: Lib.C base id 0x1000
instance c1: Lib.C base id 0x2000
module X {
  expand Lib.T(constant 0x10, type U8, instance c0, constant 3)
  constant outside = twice + fromInclude + viaE
  array OutArr = [twice] St
}
module Y {
  type Elem = U32
  expand Lib.T(constant 0x20, type Elem, instance c1, constant Lib.shadow)
}
constant z = X.twice + Y.twice + Lib.shadow
type UsesY = Y.Alias
