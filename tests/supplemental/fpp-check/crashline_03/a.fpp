module M { constant k = 3
 enum E : U8 { A = (k * 2), B = M.k } }
constant c = M.E.B.x
