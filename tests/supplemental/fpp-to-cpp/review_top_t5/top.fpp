# Private instances, serial<->typed, one output to many? duplicates of patterns with explicit connections, name clashes
module P { instance x: N.Passive base id 0x100 }
module Q { instance x: N.Passive base id 0x200 }
instance P_x: N.Passive base id 0x300
instance a: N.Active base id 0x400 queue size 2
instance a_b: N.Active base id 0x500 queue size 2
module aa { instance b: N.Active base id 0x600 queue size 2 }
topology Sub1 {
  instance P.x
  instance a
  connections C { a.cmdRegOut -> P.x.cmdRegIn }
  command connections instance P.x
}
topology Sub2 {
  import Sub1
  instance Q.x
  instance a_b
  instance aa.b
  connections C {
    a_b.cmdRegOut -> Q.x.cmdRegIn
    aa.b.typedOut -> Q.x.typedIn
    aa.b.dataOut -> Q.x.serialIn
  }
}
deployment topology Main {
  import Sub2
  instance P_x
  instance P.x
  connections C {
    a.typedOut[2] -> P_x.typedIn
    a.dataOut[1] -> P_x.dataIn
    a.serialOut -> P_x.dataIn
    a.serialOut -> P_x.serialIn
  }
  event connections instance P_x
  time connections instance P.x
  telemetry connections instance P_x { a }
}
