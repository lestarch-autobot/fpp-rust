port P
interface I { output port o: [2] P
 output port o2: P }
passive component C { output port o: [2] P }
instance c: C base id 0
topology A implements I {
  instance c
  port o = c.o
}
