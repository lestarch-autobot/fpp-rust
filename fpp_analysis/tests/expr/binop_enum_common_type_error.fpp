# The sum of two enumerated constants has their common type, the enum type
# (`CheckExprTypes.exprBinopNode` of the reference), which has no common
# type with a string
enum E { X = 1, Y = 2 }
constant c = E.X + E.Y
constant d = [c, "a"]
