module Fw { port Time(ref t: U32) }
passive component A { time get port t }
passive component S { sync input port tg: Fw.Time }
instance a: A base id 0
instance b: A base id 1
instance s: S base id 2
instance q: S base id 3
topology T {
  instance a
  instance b
  instance s
  instance q
  time connections instance s { a }
}
