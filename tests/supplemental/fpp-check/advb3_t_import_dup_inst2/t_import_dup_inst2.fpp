passive component A { }
instance a1: A base id 0x100
topology S {
private instance a1 }
topology T {
  import S
  private instance a1
}
