@ Annotations on the connections of a direct connection graph
topology T {

  instance a
  instance b

  @ Graph
  connections C {
    @ Pre
    a.p -> b.p @< Post
    @ Pre 1
    @ Pre 2
    unmatched a.p[0] -> b.p[1] @< Post 1
    @< Post 2
    a.q -> b.q, @ Pre after a comma
    b.q -> a.q # A comment
    @ Pre after a comment
    b.p -> a.p @< Post of the last connection
  } @< Graph post

  @ Pattern
  time connections instance a { b } @< Pattern post

}
