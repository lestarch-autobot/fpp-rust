port P
interface I { output port o: [2] P }
interface J { sync input port i: P }
passive component C { output port o: [2] P
 sync input port i: P }
instance c: C base id 0
topology A implements I, J {
  instance c
  port o = c.o
  port i = c.i
  port extra = c.o
}
