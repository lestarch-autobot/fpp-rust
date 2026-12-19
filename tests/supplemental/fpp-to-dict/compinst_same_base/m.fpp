passive component A {}
module M {
  instance b: A base id 0x100
  instance A: A base id 0x100
}
instance c: A base id 0x100
instance a: A base id 0x100
instance B: A base id 0x100
instance a_: A base id 0x100
instance a0: A base id 0x100
instance zero2: A base id 0
instance zero1: A base id 0
instance last: A base id 0x101
deployment topology D {
  instance c
  instance last
  instance M.b
  instance zero2
  instance a_
  instance a
  instance B
  instance a0
  instance M.A
  instance zero1
}
