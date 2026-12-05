passive component S {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  sync command X opcode 3
  event E severity fatal id 20 format "x"
}
instance s1: S base id 0x100
instance s2: S base id 0x114
