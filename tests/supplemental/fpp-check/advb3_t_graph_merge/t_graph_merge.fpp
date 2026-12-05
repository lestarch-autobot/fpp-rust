port P
passive component A {
output port o: [5] P
sync input port i: [5] P }
instance a: A base id 0
topology T {
instance a
connections C { a.o -> a.i }
connections C { a.o -> a.i }
connections D { a.o[4] -> a.i[4] } }
