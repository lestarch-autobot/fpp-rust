passive component C { time get port t }
instance c: C base id 0
topology A {
  instance c
  port x = c.t
}
