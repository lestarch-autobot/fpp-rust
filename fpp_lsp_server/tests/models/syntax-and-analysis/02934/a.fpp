module R0 {
module M { constant c = 1 }
constant M = 2
}
module R1 {
instance q: Q base id
}
module R2 {
type Q = string size
}
module R3 {
template Tm(type t) { array A = [0] t }
}
