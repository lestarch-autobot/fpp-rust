interface I {
time get port t
command recv port c }
passive component C {
import I
command reg port r
command resp port rs }
passive component D {
import I
time get port t2 }
