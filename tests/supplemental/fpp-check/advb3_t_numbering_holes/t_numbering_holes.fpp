port P
passive component A {
output port o: [5] P
sync input port i: [5] P }
instance a1: A base id 0x100
instance a2: A base id 0x200
topology T {
  instance a1
  instance a2
  connections C {
    a1.o[3] -> a2.i
    a1.o -> a2.i[2]
    a1.o -> a2.i
    a1.o[1] -> a2.i
    a1.o -> a2.i
    a1.o -> a2.i
  }
}
