module M {
  constant k = 1
  passive component C {
    constant k = 2
    array A = [k] U8
    array B = [M.k] U8
    array D = [C.k] U8
    array E = [M.C.k] U8
  }
}
