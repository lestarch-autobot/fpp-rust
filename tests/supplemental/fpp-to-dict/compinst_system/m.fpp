passive component A {}
module M {
  instance a: A base id 0x10
  instance b: A base id 0x20
  deployment topology D {
    instance b
    instance a
  }
  @ The system of the deployment
  system S: D
}
