passive component A {}
module M {
  instance a: A base id 0x10
  instance b: A base id 0x20
  deployment topology D {
    instance a
    instance b
  }
  system S: D
}
system Top: M.D
