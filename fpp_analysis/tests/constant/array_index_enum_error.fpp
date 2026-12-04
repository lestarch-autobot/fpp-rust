# An enum constant index is not an integer: an error
enum E { X, Y }
constant a = [1, 2, 3]
constant c = a[E.Y]
array Z = [c] U8 default [1, 2]
