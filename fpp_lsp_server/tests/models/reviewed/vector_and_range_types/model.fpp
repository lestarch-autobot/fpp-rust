type FwSizeStoreType = U16
constant FW_FIXED_LENGTH_STRING_SIZE = 256
constant most = 4
constant least = 1
enum E { X, Y }
type L = U32
@ a range of an alias
type R = L in [least, most)
vector V = <most: L> U8 default < least, 2 > format "{x}"
vector W = <least + 1> V default < < 1 >, < > >
dictionary vector D = <2: L> R default < least >
array A = [2] R default [ least, 2 ]
struct S {
  v: W
  r: R
  e: [2] V
} default { v = < < most > >, r = least }
constant list = < least, most >
constant second = list[least]
constant within = < { x = least, y = < most > } >
module M {
  constant count = 3
  vector V = <count> E default < E.X, E.Y >
  vector Of = <count: L> V
  module Inner {
    vector Nested = <M.count << 1> M.V
    constant c = M.count >> 1
  }
}
module template T(constant n: U32, type X) {
  vector Here = <n: L> X
  type Few = L in [0, n]
}
module N { expand T(constant 3, type R) }
constant bytes = sizeof(N.Here)
passive component C {
  vector V = <most> R
  constant own = 2
  vector Own = <own> V
  sync input port p: P
}
port P(v: V, ref w: M.V, r: R)
