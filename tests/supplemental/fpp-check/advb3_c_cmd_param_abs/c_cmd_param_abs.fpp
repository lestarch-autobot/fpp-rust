type T
active component C {
  command recv port cmdIn
  command reg port cmdReg
  command resp port cmdResp
  async command A(t: T)
}
