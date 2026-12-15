module W0 {
enum E { X = "abc" }

}
module W1 {
module M {

  topology T {

    instance M

  }

}

}
module W2 {
state machine M {
  guard g
  initial enter C
  choice C { if g enter C else enter C }
}

}
