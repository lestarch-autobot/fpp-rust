port P
active component C {
  sync input port a: [2] P
  internal port b
  match b with a
}
