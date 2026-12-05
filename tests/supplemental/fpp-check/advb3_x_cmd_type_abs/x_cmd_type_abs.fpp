type T
passive component C {
  command recv port a
  command reg port b
  command resp port c
  sync command X(a: T)
}
