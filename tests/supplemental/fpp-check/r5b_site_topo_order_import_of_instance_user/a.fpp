port P
passive component C { sync input port i: P
 output port o: P }
instance c: C base id 1
topology A { import B
 instance c }
topology B { instance A2 }
topology A2 { instance c }
