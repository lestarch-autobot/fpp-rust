locate constant D.lo at "dep.fpp"
locate constant D.hi at "dep.fpp"
locate type D.Base at "dep.fpp"

module M {

  @ Both bounds are in the range
  type Alias = D.Base in [D.lo, D.hi]

  constant bytes = sizeof(U64 in [0, 1])

}
