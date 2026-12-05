module K {
dictionary array A7 = [5] U64
}
module M {
dictionary type T10 = U8
}
module M {
module N {
deployment topology Top31 {
  instance Aai27
  instance i25
  instance M.N.i24
  instance M.i28
  instance M.i26
  telemetry packets PS0 {
    packet Pk0 group 3 {
      Aai27.ch3
      M.i26.ch2
      M.N.i24.ch8
      M.i28.ch4
    }
    packet Pk1 group 1 {
      M.i26.ch8
      M.i28.ch1
      M.i26.ch0
      M.N.i24.ch5
    }
    packet Pk2 group 3 {
      Aai27.ch5
      M.i26.ch6
      Aai27.ch8
      Aai27.ch2
    }
    packet Pk3 id 6 group 3 {
      M.N.i24.ch1
      M.N.i24.ch6
      M.i28.ch0
      i25.ch0
    }
    packet Pk4 group 3 {
      M.i26.ch1
      Aai27.ch0
      Aai27.ch1
      M.i28.ch5
    }
    packet Pk5 id 10 group 2 {
      M.N.i24.ch4
      M.i28.ch2
      M.i26.ch7
      M.N.i24.ch2
    }
    packet Pk6 group 0 {
      M.i26.ch5
      M.i28.ch8
      M.i26.ch4
    }
    packet Pk7 id 14 group 3 {
      M.i28.ch3
      M.i26.ch3
      Aai27.ch6
    }
    packet Pk8 group 3 {
      Aai27.ch7
      M.N.i24.ch3
      M.N.i24.ch0
    }
  } omit {
    M.i28.ch6
    Aai27.ch4
    M.N.i24.ch7
    M.i28.ch7
  }
}
}
}
