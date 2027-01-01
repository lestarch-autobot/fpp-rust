topology T {
  instance a0
  instance a1
  instance a2
  instance b
  connections C {
    a0.out -> b.$in
    a1.out -> b.$in
    a2.out -> b.$in
    b.out -> a0.$in
    b.out -> a1.$in
    b.out -> a2.$in
  }
}
