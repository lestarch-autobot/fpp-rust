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

  telemetry t: F32 low { red 0x1FFFFFFFFFFFFFFFFFFFFFFFF } high { orange 0x1FFFFFFFFFFFFFFFFFFFFFFFF, yellow 0x1FFFFFFFFFFFFFFFFFFFFFFFF }
  event e severity warning low format "x" throttle 0x1FFFFFFFFFFFFFFFFFFFFFFFF
  product record r: U8 id 0x1FFFFFFFFFFFFFFFFFFFFFFFF
  product container k id 0x1FFFFFFFFFFFFFFFFFFFFFFFF default priority 0x1FFFFFFFFFFFFFFFFFFFFFFFF
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
