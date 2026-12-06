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

  telemetry t: F32 low { red 0 } high { orange 0, yellow 0 }
  event e severity warning low format "x" throttle 0
  product record r: U8 id 0
  product container k id 0 default priority 0
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
