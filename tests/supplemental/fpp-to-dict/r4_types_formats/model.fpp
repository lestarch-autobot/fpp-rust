dictionary array A = [2] U32 format "{x}"
 dictionary array B = [2] F64 format "{.5e} % %%"
 dictionary array CC = [2] F32 format "{.0f}{{"
 dictionary array D = [1] I8 format "{o} {{}}"
 dictionary struct S { a: U8 format "{c}", b: [2] F32 format "{g}", c: string format "s={}", d: F64 format "{.100f}" }

passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut

  telemetry t: U32 format "{x} é \""
 telemetry u: F32 format "{.2f}%"
 telemetry v: string format "{}"

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
