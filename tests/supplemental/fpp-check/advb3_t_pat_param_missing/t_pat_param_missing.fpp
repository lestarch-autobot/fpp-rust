module Fw {
  port PrmGet(ident: U32) -> U32
  port PrmSet(ident: U32)
}
passive component S {
  sync input port pg: Fw.PrmGet
}
instance s: S base id 2
topology T {
  instance s
  param connections instance s
}
