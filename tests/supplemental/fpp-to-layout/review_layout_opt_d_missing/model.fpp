module Fw { port Cmd
 port CmdReg
 port CmdResponse
 port Time
 port Tlm }
port P(x: U32)
port Q -> U32
module A {
passive component Src { output port out: [4] P
  output port q: [2] Q
  sync input port inp: [4] P }
passive component Dst { sync input port inp: [4] P
  sync input port q: Q
  output port out: [4] P }
module B { instance s1: Src base id 1
  instance d1: Dst base id 2 }
instance s2: Src base id 3
instance d2: Dst base id 4
topology Leaf {
  instance B.s1
  instance B.d1
  connections Zeta { B.s1.out[2] -> B.d1.inp[3]
    B.s1.out -> B.d1.inp
    B.d1.out -> B.s1.inp }
  connections alpha { B.s1.q -> B.d1.q
   B.s1.q -> B.d1.q }
  connections Zeta { B.s1.out[3] -> B.d1.inp[0] }
}
topology Mid { import Leaf
  instance s2
  connections Zeta { s2.out -> B.d1.inp[1] }
  connections _under { s2.q[1] -> B.d1.q } }
module Deep { module Er { topology Top { import A.Mid
  import A.Leaf
  instance A.d2
  connections Zeta { A.s2.out -> A.d2.inp
    A.B.s1.out -> A.d2.inp }
  connections Only_Here { A.d2.out[2] -> A.s2.inp[2] }
} 
topology Empty {}
topology NoConn { instance A.d2 }
} }
}
topology A_Deep_Er_Top2 { instance A.d2 }
