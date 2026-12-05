port P
passive component C { output port o: P }
instance c: C base id 0
topology A {
  instance c
  port x = c.o
  port y = c.o
}
topology B {
  instance A
  instance d
  connections X {
    A.x -> d.i
    A.y -> d.i
  }
}
passive component D { sync input port i: [4] P }
instance d: D base id 10
