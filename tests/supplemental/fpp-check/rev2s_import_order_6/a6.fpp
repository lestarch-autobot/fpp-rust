passive component C {}
instance c0: C base id 256
instance c1: C base id 512
instance c2: C base id 768
instance c3: C base id 1024
instance c4: C base id 1280
instance c5: C base id 1536
instance c6: C base id 1792
instance c7: C base id 2048
topology Main {
  import T0
  import T1
  import T2
  import T3
  import T4
  import T5
  import T6
  import T7
}
topology T0 {
  instance c0
}
topology T1 {
  instance c1
  instance c1
}
topology T2 {
  instance c2
}
topology T3 {
  instance c3
  instance c3
}
topology T4 {
  instance c4
}
topology T5 {
  instance c5
}
topology T6 {
  instance c6
}
topology T7 {
  instance c7
}
