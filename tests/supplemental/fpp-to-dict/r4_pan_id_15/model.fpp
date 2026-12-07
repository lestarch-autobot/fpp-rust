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

  telemetry t: U8 id E.A
  event e severity fatal id E.A format "x"
  sync command k opcode E.A
  param p: U8 id E.A
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
