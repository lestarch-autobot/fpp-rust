port P
passive component A {
output port o: [2] P
sync input port i: [2] P }
instance a1: A base id 0x100
topology T {
  instance a1
  connections C {
    a1.o[1.9] -> a1.i[0.5]
  }
}
