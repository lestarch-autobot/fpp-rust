  sync command CMDAa(a: string) opcode 21
  guarded command CMDDq(a: E) opcode 43
  async command CMDn(a: U32) opcode 18
  guarded command CMDrr(a: E) opcode 42
  sync command CMDv(a: string) opcode 30
  async command CMDBBBB(a: E) opcode 51
  guarded command CMDmm(a: string) opcode 57
  sync command CMDpp(a: S2) opcode 41
  sync command CMDc(a: string) opcode 20
  event Evz(a: A) severity activity high id 21 format "{}"
  event Evyy(a: E) severity activity high id 43 format "{}"
  event Evn(a: A) severity activity high id 18 format "{}"
  event Evalpha(a: A) severity activity high id 42 format "{}"
  event EvDq(a: E) severity activity high id 30 format "{}"
  event EvBBBB(a: U32) severity activity high id 51 format "{}"
  event Evf_x(a: E) severity activity high id 57 format "{}"
  event EvCc(a: E) severity activity high id 41 format "{}"
  event Evt1(a: E) severity activity high id 20 format "{}"
  telemetry Tlv: S id 21
  telemetry TlAaBB: U32 id 43
  telemetry TlDq: S2 id 18
  telemetry TlAaAa: A id 42
  telemetry TlBravo: S2 id 30
  telemetry Tlc: E id 51
  telemetry TlBBAa: S id 57
  telemetry Tlww: A id 41
  telemetry Tlt1: S id 20
  param PrDq: E id 21 set opcode 242 save opcode 243
  param Pralpha: A id 43 set opcode 286 save opcode 287
  param Prt1: U32 id 18 set opcode 236 save opcode 237
  param Prww: E id 42 set opcode 284 save opcode 285
