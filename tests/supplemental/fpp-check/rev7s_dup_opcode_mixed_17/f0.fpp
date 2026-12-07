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
  sync command KxAaAaAa opcode 1
  sync command Kq4_long_name_for_ordering opcode 1
  sync command Kq6_long_name_for_ordering opcode 1
  sync command Kq7_long_name_for_ordering opcode 1
  sync command Kq3_long_name_for_ordering opcode 1
  sync command KxBBAaAa opcode 1
  sync command KxBBAaBB opcode 1
  sync command Kq5_long_name_for_ordering opcode 1
  sync command KxBBBBAa opcode 1
  sync command KxBBBBBB opcode 1
  sync command Kq2_long_name_for_ordering opcode 1
  sync command Kq0_long_name_for_ordering opcode 1
  sync command Kq1_long_name_for_ordering opcode 1
  sync command Kq8_long_name_for_ordering opcode 1
  sync command KxAaAaBB opcode 1
  sync command KxAaBBBB opcode 1
  sync command KxAaBBAa opcode 1
}
