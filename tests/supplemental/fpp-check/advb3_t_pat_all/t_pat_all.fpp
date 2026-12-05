module Fw {
  port Time(ref t: U32)
  port Log(ident: U32)
  port LogText(ident: U32)
  port Tlm(ident: U32)
  port PrmGet(ident: U32) -> U32
  port PrmSet(ident: U32)
}
passive component A {
  time get port t
  event port e
  text event port te
  telemetry port tl
  param get port pg
  param set port ps
}
passive component S {
  sync input port tg: Fw.Time
  sync input port lg: Fw.Log
  sync input port lt: Fw.LogText
  sync input port tm: Fw.Tlm
  sync input port pg: Fw.PrmGet
  sync input port ps: Fw.PrmSet
}
instance a: A base id 0
instance b: A base id 1
instance s: S base id 2
topology T {
  instance a
  instance b
  instance s
  time connections instance s
  event connections instance s
  text event connections instance s
  telemetry connections instance s
  param connections instance s
}
