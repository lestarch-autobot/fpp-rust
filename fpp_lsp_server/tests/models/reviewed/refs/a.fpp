port P
struct S { x: U32, y: U32 }
passive component C {
  sync input port run: P
  output port out: P
}
instance c1: C base id 0x200
instance c2: C base id 0x300
topology Top {
  instance c1
  instance c2
  connections K {
    c1.out -> c2.run
  }
}
