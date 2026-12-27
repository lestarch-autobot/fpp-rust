passive component D { output port o: P }
instance d: D base id 2
topology T { instance c1
 instance d
 connections X { d.o -> c1.p } }
