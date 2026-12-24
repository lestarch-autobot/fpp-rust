port P
passive component A {
  output port out: P
}
instance a: A base id 0x100
topology T { instance a }
