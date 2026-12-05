constant b = a + M.a + M.a2 + E.X + M.C.cc + M.C.CE.Q + M.N.E2.Z
array B = [2] T
struct BS { a: A, s: S, e: E, al: Al, ct: M.C.CT, ca: M.C.CA, cs: M.C.CS, nt: M.N.T, dt: M.DT }
port BP(a: M.C.CE)
passive component BC { import I
 output port o: P }
active component BA { state machine instance s: SM
 state machine instance s2: M.C.CSM }
instance bc: M.C base id M.dc
instance bc2: BC base id 100
topology BT { import M.T
 instance bc
 instance bc2
 connections X { bc2.o -> M.c.p } }
