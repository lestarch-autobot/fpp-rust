port P
passive component C { output port o: [2] P
 sync input port i: [2] P
 match o with i
 match i with o
 match o with o }
instance a: C base id 1
instance b: C base id 100
topology T { instance a
 instance b
 connections X { a.o -> b.i
 b.i -> a.o
 a.o[1] -> b.i[0]
 unmatched a.o[0] -> b.i[1] } }
