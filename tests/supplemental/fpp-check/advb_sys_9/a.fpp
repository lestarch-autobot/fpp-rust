port P
passive component C { sync input port p: P }
instance c: C base id 1
deployment topology T { instance c }
module M { system S: T }
module S { }
system M: T
