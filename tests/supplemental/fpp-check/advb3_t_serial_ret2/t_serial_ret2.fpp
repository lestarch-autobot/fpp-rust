port R -> U8
passive component A {
output port so: serial
sync input port r: R }
instance a1: A base id 0x100
topology T {
  instance a1
  connections C {
    a1.so -> a1.r
  }
}
