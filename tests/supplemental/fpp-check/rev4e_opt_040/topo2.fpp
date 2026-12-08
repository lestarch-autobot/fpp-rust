port P
passive component A { output port o: [2] P  sync input port i: [2] P }
instance a1: A base id 0x100
instance a2: A base id 0x200
topology Sub { instance a1  connections C { a1.o -> a1.i } }
topology T {
  import Sub
  instance a2
  connections C { a1.o -> a2.i  a2.o[1] -> a1.i[1]  a2.o[5] -> a1.i }
}
