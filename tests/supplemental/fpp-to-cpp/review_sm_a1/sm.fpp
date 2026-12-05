type T
array A = [3] U32
enum E { X, Y }
struct S { x: U32, y: string size 10 }
type Al = F64
constant c = 3
@ Top-level state machine
@ with two lines
state machine Basic {
  @ Action a
  action a
  @ Action with U32
  action aU32: U32
  action aStr: string
  action aStrS: string size 20
  action aT: T
  action aA: A
  action aE: E
  action aS: S
  action aAl: Al
  action aBool: bool
  action aF32: F32
  action aI8: I8
  action aU64: U64
  @ Guard g
  guard g
  guard gU32: U32
  guard gStr: string
  guard gS: S
  guard gT: T
  guard gAl: Al
  @ Signal s
  signal s
  signal sU32: U32 @< trailing
  signal sStr: string
  signal sStrS: string size 20
  signal sT: T
  signal sA: A
  signal sE: E
  signal sS: S
  signal sAl: Al
  signal sBool: bool
  signal sF32: F32
  signal sI8: I8
  signal sU64: U64
  signal unused
  initial do { a, a, a } enter C0
  @ choice C0
  choice C0 { if g do { a } enter S1 else do { a, a } enter C1 }
  choice C1 { if g enter C2 else enter S2 }
  choice C2 { if g enter S2 else enter S1 }
  @ State S1
  state S1 {
    entry do { a, a }
    exit do { a }
    on s if g do { a } enter S2
    on sU32 if gU32 do { aU32, a } enter S2
    on sStr if gStr do { aStr, a } enter S2.S3
    on sStrS do { aStrS, aStr }
    on sT if gT do { aT }
    on sA do { aA } enter S1
    on sE do { aE } enter S1
    on sS if gS do { aS } enter S2.S3.S4
    on sAl if gAl do { aAl }
    on sBool do { aBool }
    on sF32 do { aF32 }
    on sI8 do { aI8 }
    on sU64 do { aU64 }
  }
  state S2 {
    initial do { a } enter S3
    entry do { a }
    exit do { a, a }
    on s enter S1
    on sU32 do { aU32 }
    state S3 {
      initial enter C
      choice C { if g do { a } enter S4 else enter S5 }
      exit do { a }
      on sStr enter S2
      on sU32 if gU32 enter S5
      state S4 {
        entry do { a }
        on sT enter S5
        on s if g enter S4
        on sU32 enter CU
      }
      choice CU { if gU32 do { aU32, a } enter S5 else do { aU32 } enter CU2 }
      choice CU2 { if g enter S4 else do { aU32 } enter S5 }
      state S5 {
        on sT enter S2.S3
        on sA enter S3
        on sE enter C0
        on sU32 if g do { a, aU32 }
      }
    }
  }
}
