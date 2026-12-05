module T {
  type A1 = A2
  type A2 = T.Arr3
  array Arr3 = [2] S
  struct S { x: E, y: Arr, z: string size 7 }
  enum E : U8 { P, Q }
  array Arr = [3] T.A3
  type A3 = F64
  array Arr2 = [2] A1
}
