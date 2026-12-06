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

  telemetry t: U8 id 2147483648
  event e severity fatal id 2147483648 format "x"
  sync command k opcode 2147483648
  param p: U8 id 2147483648
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
