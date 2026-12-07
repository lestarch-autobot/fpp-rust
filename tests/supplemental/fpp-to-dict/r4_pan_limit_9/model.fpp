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

  telemetry t: F32 low { red 18446744073709551616 } high { orange 18446744073709551616, yellow 18446744073709551616 }
  event e severity warning low format "x" throttle 18446744073709551616
  product record r: U8 id 18446744073709551616
  product container k id 18446744073709551616 default priority 18446744073709551616
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
