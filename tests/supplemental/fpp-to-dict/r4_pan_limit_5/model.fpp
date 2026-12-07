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

  telemetry t: F32 low { red 2147483648 } high { orange 2147483648, yellow 2147483648 }
  event e severity warning low format "x" throttle 2147483648
  product record r: U8 id 2147483648
  product container k id 2147483648 default priority 2147483648
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
