module W0 {
passive component C {
  array A = [3] U32 default "abc"
}

}
module W1 {
constant a = 2
constant b = 1
enum E { X = a, Y = b + 1 }

}
