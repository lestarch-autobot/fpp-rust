port P0(a: U32)
port P1(a: U32)
port P2(a: U32)
port P3(a: U32)
port P4(a: U32)
port P5(a: U32)
port P6(a: U32)
port P7(a: U32)
port P8(a: U32)
module M0 { port R(a: E0)
 enum E0 { A, B } }
module M1 { port R(a: E1)
 enum E1 { A, B } }
module M2 { port R(a: E2)
 enum E2 { A, B } }
module M3 { port R(a: E3)
 enum E3 { A, B } }
module M4 { port R(a: E4)
 enum E4 { A, B } }
module M5 { port R(a: E5)
 enum E5 { A, B } }
module M6 { port R(a: E6)
 enum E6 { A, B } }
interface I {
  sync input port a2: P2
  sync input port a0: P0
  sync input port a6: P6
  sync input port a7: P7
  sync input port a1: P1
  sync input port a4: P4
  sync input port a5: P5
  sync input port a8: P8
  sync input port a3: P3
  output port r2: M2.R
  output port r1: M1.R
  output port r4: M4.R
  output port r5: M5.R
  output port r0: M0.R
  output port r6: M6.R
  output port r3: M3.R
}
interface J { import I
 sync input port z: P0 }
passive component C { import J }
passive component D { import I
 import J2 }
interface J2 { output port zz: [3] M3.R }
instance c: C base id 1
instance d: D base id 100
topology T { instance c
 instance d
 port x = c.a0
 port y = d.zz }
