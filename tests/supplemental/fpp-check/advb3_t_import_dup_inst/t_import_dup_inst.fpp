passive component A { }
instance a1: A base id 0x100
topology S { instance a1 }
topology T {
  import S
  instance a1
}
