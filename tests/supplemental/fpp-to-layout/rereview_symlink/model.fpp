port P
passive component C { sync input port i: [4] P
 output port o: [4] P }
instance a: C base id 0x100
instance b: C base id 0x200
module M { instance c: C base id 0x300
 topology T { instance a
  instance b
  instance c
  connections G1 { a.o -> b.i
   b.o[3] -> a.i[2]
   a.o[1] -> c.i }
  connections G2 { c.o -> a.i }
  connections G1 { b.o -> c.i }
 }
}
topology T { instance a
 instance b
 import M.T
 connections G1 { a.o[2] -> b.i[1] }
 connections Empty { }
}
topology NoConn { instance a }

