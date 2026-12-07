enum E { A = 2 }
constant c = 3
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

  telemetry t: F32 low { red E.A } high { orange E.A, yellow E.A }
  event e severity warning low format "x" throttle E.A
  product record r: U8 id E.A
  product container k id E.A default priority E.A
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
