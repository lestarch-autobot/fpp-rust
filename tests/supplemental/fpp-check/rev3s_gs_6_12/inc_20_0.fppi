  sync input port pinBravo: [6] Ports.P
  sync input port pinLL: [7] Ports.P
  guarded input port pinDq: [7] Ports.P
  async input port pinj0: [7] Ports.P
  guarded input port pinEEe: [8] Ports.P
  guarded input port pinCc: [6] Ports.P
  guarded input port pinXx: [6] Ports.P
  guarded input port pinEcho9: [8] Ports.P
  guarded input port pinq: [7] Ports.P
  sync input port pinSs: [8] Ports.P
  async input port pinmm: [6] Ports.P
  async input port pinHk: [8] Ports.P
  output port poutoO: [8] Ports.P
  output port poutiI: [6] Ports.P
  output port poutAa: [7] Ports.P
  output port poutkilo: [6] Ports.P
  output port poutuu: [6] Ports.P
  output port poutHk: [6] Ports.P
  output port poutrr: [6] Ports.P
  output port poutSs: [7] Ports.P
  output port poutalpha: [6] Ports.P
  output port poutz: [6] Ports.P
  output port poutDq: [8] Ports.P
  output port poutAaAa: [8] Ports.P
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  param get port prmGetOut
  param set port prmSetOut
  telemetry port tlmOut
  text event port textEventOut
  time get port timeGetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  guarded command CMDAaBB(a: string) opcode 69
  sync command CMDEcho9(a: string) opcode 12
  guarded command CMDdd(a: A) opcode 47
