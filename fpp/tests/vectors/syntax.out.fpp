type T

constant N = 2

@ the element type follows the angle brackets
vector V1 = <10> U32

vector V2 = <10> U32 default <
                               1
                               2
                             > @< post

vector V3 = <10> U32 default <
                               1
                               2
                             > format "{} counts"

vector V4 = <10> U32 default <
                             >

vector V5 = <10: U16> U32

vector V6 = <10: a.b.C> U32

vector V7 = <3: U32> string size 80

vector V8 = <N + 1> U32

vector V9 = <N >> 1> U32

vector V10 = <(N << 1): U16> U32

vector V11 = < <
                 1
               > > U32

dictionary vector V12 = <10: U8> U32

constant a = <
             >

constant b = <
             >

constant c = <
               0
               1
               2
             >

constant d = <
               <
                 0
               >
               <
               >
             >

constant e = [
               <
                 0
               >
               <
                 1
                 2
               >
             ]

constant f = <
               4 >> 1
             >

constant g = <
               1 << 2
             >

constant h = <
               0
               1
             >[1]

constant i = <
               {
                 x = 1
                 y = <
                       2
                     >
               }
             >

constant j = -<
                -1
              > + (<
                    1
                  >)

module M {

  vector V = <2> U8

  vector W = <2> U8

  constant k = <
                 1
               >.x

}

passive component C {

  vector V = <2> U8

}

state machine S {

  vector V = <2> U8

}

expand X(
          constant <
                     1
                     2
                   >
        )
