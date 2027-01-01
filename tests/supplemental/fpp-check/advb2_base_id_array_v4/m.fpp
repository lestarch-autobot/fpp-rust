passive component C {
}
instance c: C base id [1,2]
topology T {
  connections C {
    c.out -> c.$in
  }
}
