port P
interface I { sync input port o: [2] P }
passive component C { output port o: [2] P
 guarded input port g: [2] P}
instance c: C base id 0
topology A implements I {
  instance c
  port o = c.g
}
