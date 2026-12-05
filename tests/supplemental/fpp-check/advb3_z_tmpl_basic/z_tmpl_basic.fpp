module template T(constant c: U32, type Ty, instance i: I) {
  constant d = c + 1
  array A = [c] Ty
  topology Top { instance i }
}
interface I { }
passive component C { import I }
instance ci: C base id 0
module M { expand T(constant 3, type U8, instance ci) }
module N { expand T(constant 4, type string, instance ci) }
constant z = M.d + N.d
