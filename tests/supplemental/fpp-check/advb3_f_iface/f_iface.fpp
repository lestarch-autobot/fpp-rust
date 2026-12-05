port P
interface I {
sync input port a: P }
interface J {
import I
output port b: P }
passive component C {
import J }
passive component D {
import I
import J }
