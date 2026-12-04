constant a = 0
enum E { X, Y }
type T
port P
module M {
  passive component C { sync input port pIn: P }
  constant deep = 1
}
instance c: M.C base id 0x100
state machine SM
