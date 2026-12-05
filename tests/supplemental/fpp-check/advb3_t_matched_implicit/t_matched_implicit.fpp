port P
passive component A {
output port o: [3] P
sync input port i: [3] P
match o with i }
instance a1: A base id 0x100
instance a2: A base id 0x200
instance a3: A base id 0x300
topology T {
  instance a1
  instance a2
  instance a3
  connections C {
    a1.o -> a2.i
    a2.o -> a1.i
    a1.o -> a3.i
    a3.o -> a1.i
    unmatched a1.o -> a3.i
  }
}
