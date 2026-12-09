port P
passive component C { sync input port i: P
 output port o: P }
topology A { instance B
 instance c }
topology B { instance c }
instance c: C base id 1
