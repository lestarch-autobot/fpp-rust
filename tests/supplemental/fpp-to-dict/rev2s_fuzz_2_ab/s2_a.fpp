type Q

port P(a: U32)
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
  sync command K0(a: BB0)
  event E1(a: N1) severity activity low format "{}"
  telemetry T3: N4
  sync command K4(a: AaBB5)
  telemetry T5: N6
  telemetry T6: N7
  telemetry T7: N8
  event E8(a: N9) severity activity low format "{}"
  event E10(a: AaBBAaBB11) severity activity low format "{}"
  telemetry T12: Aa13
}
