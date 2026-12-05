passive component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  param get port prmGetOut
  param set port prmSetOut
  param P1: U32 default 1 id 3 set opcode 0x10 save opcode 0x11
  param P2: string size 3 default "abcd"
  external param P3: F32
}
