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

  telemetry t: F32 low { red 9223372036854775807 } high { orange 9223372036854775807, yellow 9223372036854775807 }
  event e severity warning low format "x" throttle 9223372036854775807
  product record r: U8 id 9223372036854775807
  product container k id 9223372036854775807 default priority 9223372036854775807
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
