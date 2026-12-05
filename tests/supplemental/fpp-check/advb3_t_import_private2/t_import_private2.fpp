port P
passive component A {
output port o: [5] P
sync input port i: [5] P }
instance a1: A base id 0x100
instance a2: A base id 0x200
topology S {
  private instance a1
  instance a2
}
topology T {
  import S
  connections C { a1.o -> a2.i }
}
