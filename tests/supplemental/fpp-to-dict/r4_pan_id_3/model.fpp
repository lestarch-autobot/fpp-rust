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

  telemetry t: U8 id 4294967295
  event e severity fatal id 4294967295 format "x"
  sync command k opcode 4294967295
  param p: U8 id 4294967295
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
