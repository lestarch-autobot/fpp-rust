port P
passive component S { output port o: [2] P }
passive component D { sync input port i: [2] P }
instance s: S base id 1
instance d: D base id 2
module A { topology T { instance s
 instance d
 connections First { s.o -> d.i } } }
topology A_T { instance s
 instance d
 connections Second { s.o[1] -> d.i[1] } }
