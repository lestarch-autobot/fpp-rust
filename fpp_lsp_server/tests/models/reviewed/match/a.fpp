port P
passive component C {
  output port runOut: [2] P
  output port cancelOut: [2] P
  sync input port doneIn: [2] P
  match runOut with cancelOut
  match runOut with doneIn
  match doneIn with runOut
}
