

   enum   E   :   U8   {   A   =   1   ,   B   =   2   ,   C   =   3   }   default   B
array A=[2]U8 default[1,2]format"{}"
struct S{a:U8,b:U8}default{a=1,b=2}
port P(a:U8,ref b:U8)->U8;constant c=1;constant d=2
module M{module N{}};module M{constant e=3}
type T=U8;type U
# comment
constant \
  long = \
  1
