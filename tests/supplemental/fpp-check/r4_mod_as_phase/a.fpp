module M { }
passive component C {}
instance i: C base id 0x100
topology T { instance i; port p = M.q }
