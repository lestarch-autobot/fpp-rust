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

  telemetry t: F32 low { red 18446744073709551615 } high { orange 18446744073709551615, yellow 18446744073709551615 }
  event e severity warning low format "x" throttle 18446744073709551615
  product record r: U8 id 18446744073709551615
  product container k id 18446744073709551615 default priority 18446744073709551615
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
