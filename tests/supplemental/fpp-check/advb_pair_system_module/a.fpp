port P
passive component C { sync input port p: P }
instance c: C base id 1
deployment topology T { instance c }
system X: T
module X { }
