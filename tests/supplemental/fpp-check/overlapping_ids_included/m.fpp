passive component C {
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  event E severity activity low format "é"
}
module M { include "inst.fppi" }
