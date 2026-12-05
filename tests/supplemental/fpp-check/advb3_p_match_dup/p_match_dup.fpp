port P
passive component C {
  sync input port a: [2] P
  output port b: [2] P
  output port c: [2] P
  match a with b
  match a with c
}
