module Fw { port Sched }
active component Comp {
  async input port schedIn: Fw.Sched
  @ SM in component
  state machine CSM {
    action a
    action b: U32
    guard g: U32
    signal s
    signal t: U32
    initial do { a } enter S
    state S { on s do { a } enter S; on t if g do { b } enter T }
    state T { on s enter S }
  }
  state machine Second { initial enter S; state S }
  state machine instance csm: CSM
  state machine instance csm2: CSM priority 3 assert
  state machine instance csm3: CSM priority 4 block
  state machine instance csm4: CSM drop
  state machine instance csm5: Top hook
  state machine instance sec: Second
  state machine instance ext: Ext
  state machine instance ext2: M.Ext2 priority 1 drop
}
state machine Top { signal x: string size 5; initial enter S; state S { on x enter S } }
state machine Ext
module M { state machine Ext2 }
queued component Q {
  sync input port schedIn: Fw.Sched
  state machine instance a: Top
  state machine instance b: Comp.CSM
}
