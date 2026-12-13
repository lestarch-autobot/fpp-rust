@ Pre of the graph in the included file
connections C {
  @ Pre in the included file
  a1.pOut -> a2.pIn @< Post in the included file
  @ Second pre in the included file
  a2.pOut -> a1.pIn
} @< Post of the graph in the included file
