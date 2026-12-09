port P
passive component A { output port o: [4] P
 sync input port i: [4] P
 }
instance a: A base id 0x100
instance b: A base id 0x200
instance c: A base id 0x300
module M { module N { topology T {
 instance a
 instance b
 connections G {
  a.o -> b.i } } }
 topology N_T {
 instance a
 instance b
 connections H {
  b.o -> a.i } } }
topology M_N_T {
 instance a
 instance b
 connections I {
  a.o -> a.i } }
