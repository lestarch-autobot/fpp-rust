# deep nesting (depth 12) with entry/exit at every level and cross-tree transitions
state machine Deep {
  action a
  action b: U32
  guard g: U32
  signal up: U32
  signal down
  signal self
  initial do { a } enter L1
  state L1 { entry do { a }
   exit do { a }
   initial do { a, a } enter L2
   on self enter L1
   state L2 { entry do { a }
    exit do { a }
    initial enter L3
    state L3 { entry do { a }
     exit do { a }
     initial enter L4
     state L4 { entry do { a }
      exit do { a }
      initial enter L5
      state L5 { entry do { a }
       exit do { a }
       initial enter L6
       state L6 { entry do { a }
        exit do { a }
        initial enter L7
        state L7 { entry do { a }
         exit do { a }
         initial enter L8
         state L8 { entry do { a }
          exit do { a }
          initial enter L9
          state L9 { entry do { a }
           exit do { a }
           initial enter L10
           state L10 { entry do { a }
            exit do { a }
            initial enter L11
            state L11 { entry do { a }
             exit do { a }
             initial enter L12
             state L12 { entry do { a }
              exit do { a }
              on up if g do { b, a, b } enter L1.L2.L3
              on down enter L1.L2.L3.L4.L5.L6.L7.L8.L9.L10.L11.L12
              on self do { a }
             }
             on self enter L12
            }
            on up do { b } enter Other.O2
           }
          }
         }
        }
       }
       on down enter Other
      }
     }
    }
   }
  }
  state Other { initial enter O2
    state O2 { on up enter L1.L2.L3.L4.L5.L6.L7.L8.L9.L10.L11.L12 }
    on down enter L1.L2.L3.L4.L5.L6
  }
}
