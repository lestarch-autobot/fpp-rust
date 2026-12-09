port P
passive component A { output port o: [4] P
 sync input port i: [4] P
 }
instance a: A base id 0x100
instance b: A base id 0x200
instance c: A base id 0x300
topology T {
 instance a
 instance b
 connections G {
  a.o -> b.i } }
