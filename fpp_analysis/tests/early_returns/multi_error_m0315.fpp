module W0 {
constant s = { x = 1 }
module M {
  constant s = { x = false}
  struct S { x: U32 } default s
}

}
module W1 {
constant s = { x = 1, x = 2 }

}
