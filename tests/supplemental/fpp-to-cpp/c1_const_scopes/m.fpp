module M {
  passive component C {
    constant cc = 1
    constant cs = "str"
    constant cf = 1.5
    constant cb = true
    enum CE { X, Y }
    constant ce = CE.Y
    array CA = [2] U32
    struct CS { a: CA }
    type CAbs
    type CAl = CS
  }
  state machine SM {
    constant smc = 2
    constant sms = "sm"
    enum SE { P = 9 }
    constant sme = SE.P
    state S
    initial enter S
  }
}
active component Top {
  constant t = 0x10
  state machine Inner { 
    constant deep = 4
    state S
    initial enter S
  }
  async input port p: P
}
port P
state machine External
