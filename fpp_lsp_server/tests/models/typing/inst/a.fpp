module M {
  constant Base = 0x100
  constant Stack = 1024
  port P
  active component C {
    async input port pin: P
    output port pout: P
  }
  instance c1: C base id Base \
    queue size 10 \
    stack size Stack \
    priority 3
  instance c2: C base id 0x200 queue size 10 stack size Stack priority 4
  topology T {
    instance c1
    instance c2
    connections X {
      c1.pout -> c2.pin
      c2.pout -> c1.pin
    }
  }
}
