passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  param get port prmGetOut
  param set port prmSetOut
  sync command X opcode 0xFFFFFFFF
  param P: U32 default 1
  sync command Y
}
instance c: C base id 0x100
deployment topology T { instance c }
