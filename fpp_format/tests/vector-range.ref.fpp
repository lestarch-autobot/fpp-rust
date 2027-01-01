vector V = <3: U16> U8 default < 1, 2 > format "{x}"
@ outer
dictionary vector W = <(least + 1) << 1> V default < < 1 >, < > >  @< after
vector Long = <4: U8> string size 8
constant c    = [< 1 >, < >, < 1 << 2, 8 >> 1 >]
constant many = <
    1 # one
    2
    3
>
type R = U8 in [0, 10)
type S = F32 in (--, -1.5]
array A = [3] I16 in (-5, --)
struct T {
    a: [2] U8 in [1, 2] format "{}"
    v: V
}
port P(a: U32 in [least, least + 1]) -> U8 in [0, 1]
