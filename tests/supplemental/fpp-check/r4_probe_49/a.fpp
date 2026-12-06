enum E { A, B }
enum F: U8 { A, B }
enum G: U16 { A, B }
type TE = E
constant d = E.A + F.A
array X = [2] string default d
