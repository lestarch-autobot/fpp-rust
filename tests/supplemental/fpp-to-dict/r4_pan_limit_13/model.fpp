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

  telemetry t: F32 low { red true } high { orange true, yellow true }
  event e severity warning low format "x" throttle true
  product record r: U8 id true
  product container k id true default priority true
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
