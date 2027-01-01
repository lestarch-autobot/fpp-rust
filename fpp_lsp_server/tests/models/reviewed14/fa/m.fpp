port P
passive component A {
  output port out: P
  sync input port $in: P
}
passive component B {
  sync input port $in: [3] P
  output port out: [3] P
  match out with $in
  match out with nosuchPort
}
instance a0: A base id 0x100
instance a1: A base id 0x200
instance a2: A base id 0x300
instance b: B base id 0x400
