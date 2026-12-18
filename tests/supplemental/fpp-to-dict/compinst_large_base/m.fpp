passive component A {}
instance u32max: A base id 0xFFFFFFFF
instance over: A base id 0x100000000
instance huge: A base id 0xFFFFFFFFFFFFFFFFFFFFFFFF
instance nine: A base id 9
instance ten: A base id 10
deployment topology D {
  instance huge
  instance ten
  instance over
  instance nine
  instance u32max
}
