module M {
passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry A: U32
  telemetry B: F32
  telemetry Zz: string
  telemetry a: U8
  telemetry _b: U8
}
instance c1: C base id 0x100
instance c2: C base id 0x200
instance C3: C base id 0x300
@ top
deployment topology T {
  instance c1
  instance c2
  instance C3
  @ set pre
  telemetry packets Zeta {
    @ p1 pre
    packet P1 id 5 group 3 { c1.A
      c2.B, C3.a } @< p1 post
    packet P0 group 0 { }
    packet P9 id 0xFFFF group 255 { M.c1.B }
  } omit { c1.a, M.C3.Zz, c2._b, C3._b, c1._b, c2.A, c1.Zz,c2.Zz,c2.a,C3.A,C3.B } @< set post
  telemetry packets alpha { packet X group 1 { c1.A, c1.B, c1.Zz, c1.a, c1._b, c2.A, c2.B, c2.Zz, c2.a, c2._b, C3.A, C3.B, C3.Zz, C3.a, C3._b } }
  telemetry packets Beta { packet X group 1 { c1.A, c1.A }, packet Y id 7 group 2 { c1.A } } omit { c1.B, c1.Zz, c1.a, c1._b, c2.A, c2.B, c2.Zz, c2.a, c2._b, C3.A, C3.B, C3.Zz, C3.a, C3._b }
  telemetry packets _u {} omit { c1.A, c1.B, c1.Zz, c1.a, c1._b, c2.A, c2.B, c2.Zz, c2.a, c2._b, C3.A, C3.B, C3.Zz, C3.a, C3._b }
  telemetry packets B2 {} omit { c1.A, c1.B, c1.Zz, c1.a, c1._b, c2.A, c2.B, c2.Zz, c2.a, c2._b, C3.A, C3.B, C3.Zz, C3.a, C3._b }
  telemetry packets B3 {} omit { c1.A, c1.B, c1.Zz, c1.a, c1._b, c2.A, c2.B, c2.Zz, c2.a, c2._b, C3.A, C3.B, C3.Zz, C3.a, C3._b }
}
}
