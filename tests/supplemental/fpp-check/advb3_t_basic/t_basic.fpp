port P
port Q(a: U8)
passive component A {
output port o: [2] P
sync input port i: [2] P
output port q: Q }
instance a1: A base id 0x100
instance a2: A base id 0x200
topology T {
  instance a1
  instance a2
  connections C {
    a1.o -> a2.i
    a1.o[1] -> a2.i[1]
  }
}
