port P
passive component C { output port o: [3] P
 sync input port i: [3] P }
instance c: C base id 0
topology A {
  instance c
  port x = c.o
  port y = c.i
  connections Q { c.o[0] -> c.i[0] }
}
topology B {
  instance A
  connections Z {
    A.x -> A.y
    A.x[1] -> A.y[1]
    A.x[2] -> A.y[2]
  }
}
