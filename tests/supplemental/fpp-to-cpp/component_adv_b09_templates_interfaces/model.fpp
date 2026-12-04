@ Components from module templates, and ports imported from interfaces
port P9(a: U32)
port R9(a: U32) -> U32
interface Base9 {
  @ async from interface
  async input port aIn: [2] P9 priority 5 drop
  guarded input port gIn: R9
  import Special9
}
interface Special9 {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  output port pOut: [2] P9
}
module template T9(constant n: U32, type Ty, constant s: U32) {
  array A9 = [n] Ty
  @ Component from a template
  active component C9 {
    import Base9
    match pOut with aIn
    constant k = n + 1
    async input port tIn: [k] P9 priority n block
    async command CMD(a: A9, t: Ty, str: string size s) opcode n priority k
    event EV(a: A9, t: Ty, str: string size s) severity warning high id n format "{} {} {}" throttle k
    telemetry TLM: Ty id n
    telemetry TLMS: string size s
    internal port ip(a: A9, str: string size s) priority n
    state machine SM9 { signal sg: Ty
      action act: Ty
      initial enter S
      state S { on sg do { act } enter S } }
    state machine instance sm: SM9 priority n
  }
}
module M9 { expand T9(constant 3, type F64, constant 0x10) }
module N9 { module O9 { expand T9(constant 1, type M9.A9, constant 1) } }
