  sync command CMDkilo(a: U32) opcode 76
  async command CMDAaAa(a: E) opcode 4
  guarded command CMDDq(a: S2) opcode 7
  guarded command CMDff(a: E) opcode 79
  sync command CMDww(a: S2) opcode 28
  async command CMDf_x(a: A) opcode 52
  guarded command CMDBravo(a: string) opcode 72
  guarded command CMDv(a: string) opcode 37
  guarded command CMDalpha(a: A) opcode 11
  event EvDq(a: A) severity activity high id 69 format "{}"
  event Evf_x(a: A) severity activity high id 12 format "{}"
  event Evc(a: U32) severity activity high id 47 format "{}"
  event EvXx(a: E) severity activity high id 76 format "{}"
  event EvCc(a: A) severity activity high id 4 format "{}"
  event Evww(a: E) severity activity high id 7 format "{}"
  event Evdd(a: E) severity activity high id 79 format "{}"
  event EvHk(a: E) severity activity high id 28 format "{}"
  event Evyy(a: A) severity activity high id 52 format "{}"
  event Evalpha(a: E) severity activity high id 72 format "{}"
  event EvLL(a: A) severity activity high id 37 format "{}"
  event EvAaBB(a: E) severity activity high id 11 format "{}"
  telemetry TlBBBB: U32 id 69
  telemetry Tlq: S2 id 12
  telemetry Tlf_x: U32 id 47
  telemetry Tlrr: S2 id 76
  telemetry TloO: S2 id 4
  telemetry TlEcho9: U32 id 7
  telemetry TlAaBB: A id 79
  telemetry Tln: A id 28
  telemetry TlCc: E id 52
  telemetry TlDq: A id 72
  telemetry TlHk: S id 37
  telemetry Tlv: E id 11
  param PrAaAa: U32 id 69 set opcode 338 save opcode 339
  param Prgg: U32 id 12 set opcode 224 save opcode 225
  param PrLL: E id 47 set opcode 294 save opcode 295
  param PrEEe: U32 id 76 set opcode 352 save opcode 353
  param Pralpha: E id 4 set opcode 208 save opcode 209
  param Prq: U32 id 7 set opcode 214 save opcode 215
  param Prf_x: S id 79 set opcode 358 save opcode 359
