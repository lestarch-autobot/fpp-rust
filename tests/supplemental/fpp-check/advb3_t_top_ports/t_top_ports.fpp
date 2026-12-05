port P
passive component A {
sync input port i: [2] P
output port o: P }
instance a: A base id 0
topology S {
  instance a
  port pin = a.i
  port pout = a.o
}
topology T {
  instance S
  instance b
  connections C { b.o -> S.pin
S.pout -> b.i }
}
instance b: A base id 100
