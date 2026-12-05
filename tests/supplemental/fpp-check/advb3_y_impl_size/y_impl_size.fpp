port P
interface I { output port o: [3] P }
passive component C { output port o: [2] P }
instance c: C base id 0
topology A implements I {
  instance c
  port o = c.o
}
