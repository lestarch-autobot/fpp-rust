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

  telemetry t: F32 low { red 4294967296 } high { orange 4294967296, yellow 4294967296 }
  event e severity warning low format "x" throttle 4294967296
  product record r: U8 id 4294967296
  product container k id 4294967296 default priority 4294967296
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
