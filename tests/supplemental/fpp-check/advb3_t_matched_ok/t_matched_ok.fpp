port P
passive component A {
output port o: [2] P
sync input port i: [2] P
match o with i }
instance a1: A base id 0x100
instance a2: A base id 0x200
topology T {
  instance a1
  instance a2
  connections C {
    a1.o[0] -> a2.i[0]
    a2.o[0] -> a1.i[0]
    a1.o -> a2.i
    a2.o -> a1.i
  }
}
