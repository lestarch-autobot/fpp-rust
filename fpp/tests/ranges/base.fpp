# The model of ranges.fpp with the base type of each range type, and with the
# default values that the range types have
locate constant D.lo at "dep.fpp"
locate constant D.hi at "dep.fpp"
locate type D.Base at "dep.fpp"

module M {

  @ Both bounds are in the range
  type Alias = D.Base

  @ The default value is the one closest to zero
  array A = [3] U8 default 5

  array B = [2] F32 default 0.25

  struct S {
    x: I32
    y: [4] U16 format "{d}"
    z: Alias
  } default { x = -3, y = 7, z = 2 }

  constant bytes = sizeof(U64)

  port P(a: U32, ref b: F64) -> I8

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
    sync command CMD(n: U8)
    event E(v: D.Base) severity activity low format "{}"
    telemetry T: U32 update on change
    param Q: F32 default 0.5
  }

}
