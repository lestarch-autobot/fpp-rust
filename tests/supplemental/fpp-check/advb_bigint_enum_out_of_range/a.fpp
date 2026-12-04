constant c = 0x10000000000000000 * 0x10000000000000000
enum E : U64 { A = c }
array B = [c - c + 2] E
constant d = -c
enum F : I8 { X = d }
