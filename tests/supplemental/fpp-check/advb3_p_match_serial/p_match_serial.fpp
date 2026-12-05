port P
passive component C {
  sync input port a: [2] serial
  output port b: [2] P
  match a with b
}
