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

  telemetry t: F32 low { red 4294967295 } high { orange 4294967295, yellow 4294967295 }
  event e severity warning low format "x" throttle 4294967295
  product record r: U8 id 4294967295
  product container k id 4294967295 default priority 4294967295
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
