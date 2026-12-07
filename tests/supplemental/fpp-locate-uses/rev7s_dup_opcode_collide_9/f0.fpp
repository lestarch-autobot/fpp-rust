# every command has the same opcode; every event, channel, param the same id
passive component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  telemetry port tlmOut
  time get port timeGetOut
  param get port prmGetOut
  param set port prmSetOut
  sync command KxAaAaAaAa opcode 1
  sync command KxAaAaAaBB opcode 1
  sync command KxAaAaBBAa opcode 1
  sync command KxAaAaBBBB opcode 1
  sync command KxAaBBAaAa opcode 1
  sync command KxAaBBAaBB opcode 1
  sync command KxAaBBBBAa opcode 1
  sync command KxAaBBBBBB opcode 1
  sync command KxBBAaAaAa opcode 1
}
