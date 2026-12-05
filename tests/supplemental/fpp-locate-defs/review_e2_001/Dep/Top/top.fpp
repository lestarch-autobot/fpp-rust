module Dep {
  constant baseId = 0x100
  instance c1: MyLib.C base id baseId queue size 10 stack size 4096 priority 7
  instance c2: MyLib.C base id baseId + 0x1000 queue size 10
  topology T {
    instance c1
    instance c2
    connections A {
      c1.pout -> c2.pin
      c2.pout -> c1.pin
    }
    connections B { }
  }
}
