module Fw { port Time }
passive component Src {
  sync input port timeGetIn: Fw.Time
}
passive component Bad {
}
instance src: Src base id 0x100
instance t1: Bad base id 0x200
instance t2: Bad base id 0x300
instance t3: Bad base id 0x400
instance t4: Bad base id 0x500
instance t5: Bad base id 0x600
instance t6: Bad base id 0x700
instance t7: Bad base id 0x800
@ A pattern with more than four explicit targets, all invalid: the
@ reference checks the targets in the iteration order of a Set of
@ (ComponentInstance, Location) pairs.
topology T {
  instance src
  instance t1
  instance t2
  instance t3
  instance t4
  instance t5
  instance t6
  instance t7
  time connections instance src {
    t1, t2, t3, t4, t5, t6, t7
  }
}
