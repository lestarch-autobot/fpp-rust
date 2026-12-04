@ line 1
@ line 2 with "quotes" and \ backslash and */ and /* and //
@
@   indented
enum E { @ pre A
  A @< post A
  @ pre B 1
  @ pre B 2
  B @< post B
} @< post E
@ é unicode
array A = [2] U8 @< post */
@ s
struct S { @ m
  m: U8 @< pm
  @ 
  n: U8
} @< ps
@ c
constant c = 1 @< post c
@ p
port P(@ a
 a: U8 @< pa
) @< pp
@ t
type T = U8 @< pt
@ abs
type Abs @< pabs
