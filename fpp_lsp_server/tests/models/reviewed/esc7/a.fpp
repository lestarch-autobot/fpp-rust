port P
passive component C {
  sync input port run: P
  output port out: P
}
instance plain: C base id 0x200
instance $other: C base id 0x300
topology Top {
  instance plain
  instance $other
  connections K {
    plain.out -> $other.run
  }
}
