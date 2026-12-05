active component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  async command A priority -5
  async command B priority 1.5
}
