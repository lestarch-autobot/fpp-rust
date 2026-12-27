passive component C { sync input port p: P
 output port o: P }
instance c1: C base id 1
instance c2: C base id 2
topology T { instance c1
 instance c2
 connections X { c1.o -> c2.p } }
