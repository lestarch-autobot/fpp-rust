constant a = <1, 2, 3>
constant b = <>
constant c = [<(1 + 2)>, < a.b, 4 >]
constant d = { m = <1, <2, 3> >, n = true }
constant e = <
  1
  2
>[0]
vector V1 = <3> U8
vector V2 = <(1 + 2): U16> U8 default <1, 2> format "{} x"
vector V3 = <a.b: FwSizeType> string size 10 default <"a", "b">
dictionary vector V4 = <n + 1> a.V1 format "{}"
@ before
vector V5 = <2: U8> F32 default <1.5> @< after
module M {
  vector V6 = <3> V1
}
passive component C {
  vector V7 = <3> V1; constant f = <1>
}
