locate constant D.lo at "dep.fpp"
locate constant D.hi at "dep.fpp"
locate type D.Base at "dep.fpp"

module M {

  @ Both bounds are in the range
  type Alias = D.Base in [D.lo, D.hi]

  @ The default value is the one closest to zero
  array A = [3] U8 in [5, 10)

  array B = [2] F32 in (-1.5, --) default 0.25

  struct S {
    x: I32 in (--, -3]
    y: [4] U16 in (0, 100] format "{d}"
    z: Alias
  } default { y = 7 }

  constant bytes = sizeof(U64 in [0, 1])

  port P(a: U32 in [1, 2], ref b: F64 in (0, 1)) -> I8 in [-1, 1]

  passive component C {
    sync input port p: P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    telemetry port tlmOut
    param get port prmGetOut
    param set port prmSetOut
    time get port timeGetOut
    sync command CMD(n: U8 in [1, 9])
    event E(v: D.Base in [0, D.hi]) severity activity low format "{}"
    telemetry T: U32 in [0, 1000] update on change
    param Q: F32 in [0, 1] default 0.5
  }

}
