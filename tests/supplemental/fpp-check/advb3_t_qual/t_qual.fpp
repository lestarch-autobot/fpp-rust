port P
module M {
  passive component A {
output port o: [5] P
sync input port i: [5] P }
  instance a: A base id 0
  module N {
instance a: M.A base id 100 }
  topology T {
instance a
instance N.a
instance M.a2
connections C { a.o -> N.a.i
M.N.a.o -> M.a.i
a2.o -> a.i } }
  instance a2: A base id 200
}
