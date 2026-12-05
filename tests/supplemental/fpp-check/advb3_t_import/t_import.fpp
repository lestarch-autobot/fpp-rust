port P
passive component A {
output port o: [5] P
sync input port i: [5] P }
instance a1: A base id 0x100
instance a2: A base id 0x200
instance a3: A base id 0x300
topology S {
  instance a1
  instance a2
  connections C { a1.o -> a2.i }
}
topology T {
  import S
  instance a3
  connections C { a3.o -> a1.i }
  connections D { a3.o -> a2.i }
}
