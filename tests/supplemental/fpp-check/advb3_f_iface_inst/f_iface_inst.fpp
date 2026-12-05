port P
interface I {
sync input port a: [2] P
output port b: [2] P }
passive component C {
import I }
instance c: C base id 0
topology T {
instance c: I
connections X { c.b -> c.a } }
