port P
interface I {
sync input port i: [2] P
output port o: P }
passive component A {
import I }
instance a: A base id 0
topology T {
instance a
connections C { a.o -> a.i } }
