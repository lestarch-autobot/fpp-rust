port P
passive component A { time get port timeGetOut
 output port o: P }
passive component Tm { sync input port timeGetIn: Fw.Time
  sync input port i: [10] P }
module Fw { port Time }
instance a: A base id 0x100
instance b: A base id 0x200
instance tm: Tm base id 0x300
topology T {
 instance a
 instance b
 instance tm
 time connections instance tm

 connections C {
  a.o -> tm.i
  b.o -> tm.i } }
