passive component A {}
passive component B {}
instance b: B base id 0x200
instance a: A base id 0x100
instance a2: A base id 300
deployment topology D {
  instance a2
  instance b
  instance a
}
