array A = [3] U16
dictionary constant Kmm = 2
dictionary constant KSs = 3
dictionary constant KBravo = true
dictionary constant KAa = "s9"
dictionary struct DS { dHk: U8, df_x: U8, dCc: U8, dmm: U8, dff: U8, dt1: U8, dv: U8, diI: U8, dj0: U8, dXx: U8, dgg: U8, dDq: U8 }
constant CS = { sAaBB = 0, soO = 1, siI = 2, sn = 3, salpha = 4, sgg = 5, syy = 6, sf_x = 7, sBBAa = 8, suu = 9, skilo = 10, srr = 11 }
active component C {
  include "inc_20_0.fppi"
  include "inc_20_1.fppi"
  include "inc_20_2.fppi"
}
passive component Q {
  include "inc_21_0.fppi"
  include "inc_21_1.fppi"
  include "inc_21_2.fppi"
}
instance instoO: Q base id 2000
instance instiI: C base id 3000 queue size 10 stack size 100 priority 1
instance instAaBB: Q base id 4000
instance instCc: C base id 9000 queue size 10 stack size 100 priority 1
instance instEcho9: Q base id 10000
