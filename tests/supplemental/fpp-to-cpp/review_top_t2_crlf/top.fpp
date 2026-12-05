# Every pattern kind, with and without target lists; diamond imports; nested modules
module AA { module B {
  instance act1: N.Active base id 0x100 queue size 1
  instance act2: N.Active base id 0x200 queue size 0x10 stack size 1 priority 0 cpu 0
  instance act3: N.Active base id 0x300 queue size 3 cpu 1
  instance act4: N.Active base id 0x400 queue size 3 stack size 0xFFFFFFFF
} }
instance q: N.Queued base id 0x10000 queue size 1
instance pas: N.Passive base id 0x20000
instance pas2: N.Passive base id 0x30000
instance $health: Svc.Health base id 0x40000
instance health2: Svc.Health base id 0x50000

module X {
  topology Base {
    instance AA.B.act1
    instance pas
    command connections instance pas
  }
  topology Left {
    import Base
    instance AA.B.act2
    instance q
    time connections instance pas { AA.B.act2 }
    connections C { AA.B.act2.pingOut -> AA.B.act1.pingIn }
  }
  topology Right {
    import Base
    instance AA.B.act3
    instance q
    time connections instance pas { AA.B.act3, q }
    connections C { AA.B.act3.pingOut -> AA.B.act1.pingIn }
  }
  module Y {
    @ Diamond
    @ second line of annotation with unicode: ñ é 日本 "quotes" \ backslash */ end
    deployment topology Diamond {
      import Left
      import Right
      instance AA.B.act4
      instance pas2
      instance $health
      instance health2
      event connections instance pas2
      text event connections instance pas { AA.B.act4, AA.B.act1 }
      telemetry connections instance pas2 { q, AA.B.act1 }
      param connections instance pas { AA.B.act4 }
      health connections instance health2 { q }
      connections C { AA.B.act4.pingOut -> AA.B.act1.pingIn }
    } @< post annotation
  }
}
