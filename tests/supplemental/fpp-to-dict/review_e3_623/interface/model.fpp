port P
interface I { sync input port a: P
  output port b: P }
passive component C { import I }
instance c: C base id 1
topology T1 { instance c }
topology T2 { import T1 }
