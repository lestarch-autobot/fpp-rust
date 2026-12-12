module T { constant b = 1 }
module N { expand T {
 constant a = 0
} }
constant c = N.a
