port P
passive component C { output port o: P }
instance c: C base id 0
topology A {
  port x = c.o
}
