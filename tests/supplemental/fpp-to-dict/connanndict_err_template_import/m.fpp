port P

passive component A {
  output port pOut: [4] P
  sync input port pIn: [4] P
  match pOut with pIn
}

passive component B {
  output port pOut: [4] P
  sync input port pIn: [4] P
}

instance a1: A base id 0x100
instance a2: A base id 0x200
instance b1: B base id 0x300
instance b2: B base id 0x400

module template MT(constant c: U32) {
  topology T {
    instance a1
    instance a2
    instance b1
    instance b2
    @ The graph
    connections C {
      @ Pre with the parameter
      b1.pOut[c] -> b2.pIn[c] @< Post with the parameter
      @ Pre without
      unmatched a1.pOut[0] -> a2.pIn[0] @< Post without
      unmatched a2.pOut[0] -> a1.pIn[0]
    } @< Post of the graph
  }
}

@ First expansion
expand MT(constant 1) @< Post of the first expansion

module M {
  expand MT(constant 2)
}

@ The deployment: a deployment topology cannot appear in a template
deployment topology D {
  import T
  import M.T
}
