enum E { A, B }
 struct S { x: U8, e: E }
 array AR = [2] S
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

  param a: U8
 param b: S default { x = 3 }
 param c: AR
 param d: string size 4 default "é"
 param e: E default E.B id 0x40 set opcode 0x50 save opcode 0x51
 param f: F32 default 1
 param g: bool default true
 external param h: U8 default 256 - 1
 param i: F64 default 0.1

}
instance c: C base id 0x100
deployment topology T {
  instance c

}
