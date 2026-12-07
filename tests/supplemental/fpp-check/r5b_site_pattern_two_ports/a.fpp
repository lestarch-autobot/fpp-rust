module Fw { port Time }
passive component C { time get port t }
passive component S { sync input port a: Fw.Time
 sync input port b: Fw.Time }
instance c: C base id 1
instance s: S base id 100
topology T { instance c
 instance s
 time connections instance s }
