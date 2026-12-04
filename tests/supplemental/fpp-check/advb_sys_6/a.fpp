port P
passive component C { sync input port p: P }
instance c: C base id 1
deployment topology T { instance c }
system S: T
module S { constant a = 1 }
constant b = S.a
