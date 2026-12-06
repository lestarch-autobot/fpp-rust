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

  telemetry t: F32 low { red c } high { orange c, yellow c }
  event e severity warning low format "x" throttle c
  product record r: U8 id c
  product container k id c default priority c
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
