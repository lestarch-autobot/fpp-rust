module Fw {
port Time(ref t: U32) }
passive component A {
time get port t }
passive component S {
sync input port tg: Fw.Time
sync input port tg2: Fw.Time }
instance a: A base id 0
instance s: S base id 2
topology T {
  instance a
  instance s
  time connections instance s
}
