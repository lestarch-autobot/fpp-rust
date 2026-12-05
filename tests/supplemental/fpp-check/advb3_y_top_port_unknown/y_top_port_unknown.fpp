port P
passive component C { output port o: [3] P }
instance c: C base id 0
topology A {
  instance c
  port x = c.o
}
topology B {
  instance A
  connections Z {
    A.q -> A.x
  }
}
