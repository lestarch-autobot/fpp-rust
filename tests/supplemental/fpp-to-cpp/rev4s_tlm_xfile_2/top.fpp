instance c1: C base id 0x100
instance c2: C base id 0x200
instance d1: D base id 0x300
instance d2: D base id 0x400
deployment topology Top {
  instance c1
  instance c2
  instance d1
  instance d2
  telemetry packets P {
    packet P0 id 0 group 0 { c1.a }
  } omit {
    c1.b, c1.c, c1.d, c1.e, c1.f, c1.h, c1.i, c1.j, c1.k
    c2.a, c2.b, c2.c, c2.d, c2.e, c2.f, c2.h, c2.i, c2.j, c2.k
    d1.a, d1.b, d1.c, d2.a, d2.b, d2.c
  }
  telemetry packets Q {
    packet P0 id 0 group 0 { c1.a, c2.b, d1.c }
    packet P1 id 1 group 1 { c1.k, d2.a }
  } omit {
    c1.b, c1.c, c1.d, c1.e, c1.f, c1.h, c1.i, c1.j
    c2.a, c2.c, c2.d, c2.e, c2.f, c2.h, c2.i, c2.j, c2.k
    d1.a, d1.b, d2.b, d2.c
  }
}
