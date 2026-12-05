dictionary constant Kmm = 2
dictionary constant Kkilo = true
dictionary constant Kj0 = 5
dictionary constant KXx = 12.0
passive component Q {
  include "inc_18_0.fppi"
  include "inc_18_1.fppi"
  include "inc_18_2.fppi"
}
instance instAa: C base id 1000 queue size 10 stack size 100 priority 1
instance instww: C base id 3000 queue size 10 stack size 100 priority 1
instance instv: C base id 9000 queue size 10 stack size 100 priority 1
topology Sub0 {
  instance instBB
  instance instalpha
}
topology Sub1 {
  include "inc_29_0.fppi"
  include "inc_29_1.fppi"
  include "inc_29_2.fppi"
}
deployment topology T {
  include "inc_31_0.fppi"
  include "inc_31_1.fppi"
  include "inc_31_2.fppi"
}
