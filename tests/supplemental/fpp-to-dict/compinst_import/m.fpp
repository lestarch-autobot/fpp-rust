passive component A {}
passive component B {}
instance a: A base id 0x100
instance b: B base id 0x200
instance c: A base id 0x300
instance d: B base id 0x400
instance e: A base id 0x500
topology Leaf {
  instance a
  instance b
}
module M {
  topology Mid {
    import Leaf
    instance c
    instance d
  }
}
deployment topology D {
  import M.Mid
  instance e
}
deployment topology Twice {
  import Leaf
  import M.Mid
  instance a
}
deployment topology OnlyImports {
  import Leaf
}
