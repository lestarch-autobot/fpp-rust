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

deployment topology T {
  instance a1
  instance a2
  instance b1
  instance b2
  connections C {
    @ Pre 1
    @ Pre 2
    @
    @   Pre 4 with spaces  
    a1.pOut[0] -> a2.pIn[0] @< Post 1
                            @< Post 2
    @< Post 3

    @< Post 4 after a blank line
    @
    a2.pOut[0] -> a1.pIn[0] @<
    @@ doubled
    b1.pOut[1 + 1] -> b2.pIn[3] @<< doubled
    b2.pOut -> b1.pIn @< @ not a pre annotation
  }
}
