port P
passive component A { output port o: [4] P  sync input port i: [4] P  match o with i }
instance a1: A base id 0x100
instance a2: A base id 0x100
topology T {
  instance a1
  instance a2
  connections C { a1.o -> a2.i  a1.o[3] -> a2.i[3]  unmatched a1.o[1] -> a2.i[2] }
}
