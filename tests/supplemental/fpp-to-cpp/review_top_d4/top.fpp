# empty topologies, only imports, zero-connection deployments, topology instance with unconnected ports
instance a1: N.Active base id 0x100 queue size 1
instance p: N.Passive base id 0x200
topology Empty { }
deployment topology EmptyDep { }
topology OnlyImport { import Empty }
topology Ports { instance a1
  port po = a1.pingOut
  port pi = a1.pingIn
  port ty = a1.typedOut }
deployment topology UsesPorts { instance Ports
  instance p
  connections C { Ports.ty[2] -> p.typedIn
    Ports.po -> Ports.pi } }
deployment topology Lonely { instance p
  command connections instance p
  time connections instance p }
