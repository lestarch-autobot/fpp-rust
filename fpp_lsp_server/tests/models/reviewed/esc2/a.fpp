port P
passive component C {
  sync input port run: P
  output port out: P
}
instance $health: C base id 0x100
instance plain: C base id 0x200
topology Top {
  instance $health
  instance plain
  port a = plain.run
  port b = $health.run
  connections K {
    plain.out -> $health.run
    $health.out -> plain.run
  }
}
