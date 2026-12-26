module B { passive component D { sync input port p: [2] Fw.Time }
 instance d: D base id 0x100
 topology T { instance d
 connections X { d.p[5] -> d.p } } }
