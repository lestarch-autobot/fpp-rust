module M {
  port P(a: U32)
  passive component C {
    sync input port pin: P
    output port pout: P
  }
  instance c1: C base id 0x100
  instance c2: C base id 0x200
  instance : C base id 0x300
  topology T {
    instance c1
    instance c2
    instance 
    connections X {
      c1.pout -> c2.pin
      c1.pout -> .pin
    }
    connections  {
      c2.pout -> c1.pin
    }
  }
  topology {
    instance c1
  }
  passive component {
    sync input port pin: P
  }
}
