@ pre
constant a = ( ( 1 ) ) + - 2 * ( 3 - 4 ) / 5 @< post
constant b = [ [ 1 , 2 ] , [ 3 , 4 ] ]
constant c = { x = { y = 1 } , z = [ a . x ] }
constant d = a.b.c.d
constant e = "ü" ; constant f = """
  multi "q"
  """
module M { module N { type T = M.N.U ; type U = string size a + 1 } }
enum E : U8 { A = 1 , B = E.A + 1 } default E.A
struct S { x : [ 3 ] U32 format "{x}" , y : M.N.T } default { x = 1 }
array A = [ 2 * 3 ] S default [ { x = 1 } , { y = "" } , { }, {}, {}, {} ] format "{}"
port P ( ref a : U32 , b : string size 3 ) -> M.N.T
state machine SM { action a : U32 ; guard g ; signal s : U32
  initial do { a , a } enter X
  state X { on s if g do { a } enter Y ; entry do { a } ; exit do { a }
    choice C { if g do { a } enter Y else do { a } enter X } }
  state Y { initial enter Z ; state Z ; on s do { a } }
}
active component C {
  async input port p : [ 2 ] P priority 1 + 2 assert
  output port o : P
  match o with p
  internal port i ( a : U32 ) priority 3 drop
  state machine instance sm : SM priority 1 hook
  product container K id 0x10 default priority 3
  product record R : U32 array id 1
}
instance c : C base id 0x100 queue size 10 stack size 1024 priority 3 cpu 1 {
  phase Phases.x """ code """
}
topology T { instance c
  connections X { c.o [ 0 ] -> c.p [ 1 ] , unmatched c.o[1] -> c.p[0] }
  health connections instance c
  telemetry packets Pk { packet A id 1 group 2 { c.x } } omit { c.y }
}
locate constant q at "q.fpp" ; locate type M.T at "t.fpp"
