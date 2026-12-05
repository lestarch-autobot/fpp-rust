port P
passive component A {
output port o: [2] P
sync input port i: [2] P
match o with i }
passive component B {
output port o: [4] P
sync input port i: [4] P }
instance a1: A base id 0x100
instance b: B base id 0x200
topology T {
  instance a1
  instance b
  connections C {
    a1.o -> b.i
    b.o -> a1.i
    a1.o -> b.i
    b.o -> a1.i
    a1.o -> b.i
    b.o -> a1.i
  }
}
