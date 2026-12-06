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

  telemetry t: U8 id -(-2)
  event e severity fatal id -(-2) format "x"
  sync command k opcode -(-2)
  param p: U8 id -(-2)
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
