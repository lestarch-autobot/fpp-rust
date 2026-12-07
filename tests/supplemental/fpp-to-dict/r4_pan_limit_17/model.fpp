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

  telemetry t: F32 low { red 1+1 } high { orange 1+1, yellow 1+1 }
  event e severity warning low format "x" throttle 1+1
  product record r: U8 id 1+1
  product container k id 1+1 default priority 1+1
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
