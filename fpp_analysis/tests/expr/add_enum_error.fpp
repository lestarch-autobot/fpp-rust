# Adding two enum constants yields the enum type with a value of the
# representation type, which does not promote to an array of the enum
enum E { A, B }
constant d = E.A + E.B
array X = [2] E default d
