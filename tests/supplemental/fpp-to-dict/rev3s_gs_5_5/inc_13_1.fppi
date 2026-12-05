  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  async command CMDEEe(a: string) opcode 39
  async command CMDf_x(a: string) opcode 23
  guarded command CMDt1(a: A) opcode 9
  sync command CMDuu(a: E) opcode 21
  guarded command CMDLL(a: S) opcode 17
  event Evf_x(a: U32) severity activity high id 39 format "{}"
  event EvEEe(a: U32) severity activity high id 23 format "{}"
  event Evz(a: A) severity activity high id 9 format "{}"
  event Evc(a: A) severity activity high id 21 format "{}"
  event Evpp(a: A) severity activity high id 17 format "{}"
  telemetry TlAa: A id 39
  telemetry Tlj0: E id 23
  telemetry Tldd: E id 9
  telemetry Tlc: S2 id 21
  telemetry TlBBAa: E id 17
