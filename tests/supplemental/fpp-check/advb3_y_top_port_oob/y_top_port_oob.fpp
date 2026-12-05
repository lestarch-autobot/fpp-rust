port P
passive component C { output port o: [3] P
 sync input port i: [3] P }
instance c: C base id 0
topology A {
  instance c
  port x = c.o
  port y = c.i
}
topology B {
  instance A
  connections Z {
    A.x[3] -> A.y
  }
}
