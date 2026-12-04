# comment
module   M{constant a=1;constant b=2
  enum E{A,B
  C,D,
  }
array A=[ \
  2 ] \
  U8 default [ 1
  2 ]
  struct S{x:U8;y:U8
  z: U8,} default{x=1;y=2
  }
  port P(a:U8
   b:U8,)
}
module M { module M { constant M = 1 } }
module M { constant z = M.M + M.M.M }
@ dangling annotation before nothing
@< dangling post
