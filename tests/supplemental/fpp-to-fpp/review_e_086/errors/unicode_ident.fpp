module Fw {
  port Cmd(opCode: U32, cmdSeq: U32, args: string size 40)
  port CmdReg(opCode: U32)
  port CmdResponse(opCode: U32, cmdSeq: U32, response: U32)
  port Log(id: U32, timeTag: U32, severity: U32, args: string)
  port LogText(id: U32, timeTag: U32, severity: U32, text: string)
  port Time(ref time: U32)
  port Tlm(id: U32, timeTag: U32, val: string)
  port PrmGet(id: U32, ref val: string) -> U32
  port PrmSet(id: U32, val: string)
}
module Été {
  @ Unicode "quoted" \ annotation — 日本語 😀
  enum Couleur : U8 { Rouge = 1, Vert, Bleu } default Vert
  struct Pt { x: F32, y: F32 format "{.3f}", tag: string size 8, c: Couleur, a: [3] U16 }
  array Pts = [4] Pt
  type Alias = Pts
  constant N = 0xFF + 1 * (2 - -3)
  constant S = "tab\there \"q\" \\ é"
  port P(a: Alias, ref s: string size N)
}
