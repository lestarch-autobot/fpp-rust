port R -> U8
passive component A {
sync input port i: [2] serial
output port r: R }
instance a1: A base id 0x100
topology T {
  instance a1
  connections C {
    a1.r -> a1.i
  }
}
