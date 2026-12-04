# A floating-point index is not an integer: an error
constant a = [1, 2, 3]
constant c = a[1.5]
array Z = [c] U8 default [1, 2]
