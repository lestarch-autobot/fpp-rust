# two packet sets whose generated file names collide: A + B_C and A_B + C
instance p: N.Passive base id 0x200
deployment topology A { instance p
  telemetry packets B_C { } }
deployment topology A_B { instance p
  telemetry packets C { } }
