passive component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  sync command A priority 1
}
