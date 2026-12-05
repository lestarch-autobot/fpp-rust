interface I { time get port t }
passive component C { time get port t }
instance c: C base id 0
topology A implements I {
  instance c
  port t = c.t
}
