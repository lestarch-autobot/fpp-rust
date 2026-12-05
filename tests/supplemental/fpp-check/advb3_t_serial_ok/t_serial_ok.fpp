port P(a: U8)
port R -> U8
passive component A {
output port o: [2] P
sync input port i: [2] serial
output port so: serial
sync input port pi: P
output port r: R }
instance a1: A base id 0x100
topology T {
  instance a1
  connections C {
    a1.o -> a1.i
    a1.so -> a1.pi
    a1.so -> a1.i
  }
}
