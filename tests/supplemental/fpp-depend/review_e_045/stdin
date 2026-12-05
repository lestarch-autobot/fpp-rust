module Ete {
  @ Unicode "quoted" \ annotation — 日本語 😀
  enum Couleur : U8 { Rouge = 1, Vert = 2, Bleu = 7 } default Vert
  struct Pt { x: F32, y: F32 format "{.3f}", tag: string size 8, c: Couleur, a: [3] U16 }
  array Pts = [4] Pt
  type Alias = Pts
  constant N = 0xFF + 1 * (2 - -3)
  constant S = "tab\there \"q\" \\ é"
  port P(a: Alias, ref s: string size N)
}
