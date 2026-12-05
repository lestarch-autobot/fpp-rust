port P
passive component C { output port o: P }
instance c: C base id 0
topology A {
  instance c
  port x = c.o
  port x = c.o
}
