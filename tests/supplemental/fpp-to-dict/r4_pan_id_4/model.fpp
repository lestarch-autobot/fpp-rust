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

  telemetry t: U8 id 4294967296
  event e severity fatal id 4294967296 format "x"
  sync command k opcode 4294967296
  param p: U8 id 4294967296
}
instance c: C base id 0x100
deployment topology T {
 instance c

}
