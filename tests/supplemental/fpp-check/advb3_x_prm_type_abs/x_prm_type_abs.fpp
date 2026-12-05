type T
struct S { x: T }
passive component C {
  command recv port a
  command reg port b
  command resp port c
  param get port pg
  param set port ps
  param X: S
}
