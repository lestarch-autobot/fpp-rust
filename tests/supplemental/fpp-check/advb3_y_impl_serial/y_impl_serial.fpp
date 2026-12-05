port P
interface I { output port o: serial }
passive component C { output port o: P
 output port s: serial }
instance c: C base id 0
topology A implements I {
  instance c
  port o = c.o
}
topology B implements I {
  instance c
  port o = c.s
}
