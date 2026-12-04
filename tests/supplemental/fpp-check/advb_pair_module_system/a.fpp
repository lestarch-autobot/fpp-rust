port P
passive component C { sync input port p: P }
instance c: C base id 1
deployment topology T { instance c }
module X { }
system X: T
