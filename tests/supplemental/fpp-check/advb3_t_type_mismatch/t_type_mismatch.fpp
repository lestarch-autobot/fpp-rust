port P
port Q
passive component A {
output port o: [2] P
sync input port i: [2] Q }
instance a1: A base id 0x100
topology T {
  instance a1
  connections C {
    a1.o -> a1.i
  }
}
