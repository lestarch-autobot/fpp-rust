passive component C {
  telemetry port tlmOut
  time get port timeGetOut
  telemetry ch0: U32
  telemetry ch1: U32
  telemetry ch2: U32
  telemetry ch3: U32
  telemetry ch4: U32
  telemetry ch5: U32
  telemetry ch6: U32
  telemetry ch7: U32
}
instance c1: C base id 0x100
instance c2: C base id 0x200
deployment topology Top {
  instance c1
  instance c2
  telemetry packets Zeta {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets alpha {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets Beta {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets AaAa {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets BBBB {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets gamma {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets Q {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets P9 {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets m {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets Delta {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
  telemetry packets e {
    packet P0 id 0 group 0 { c1.ch0, c2.ch1 }
    packet P1 id 1 group 1 { c1.ch2 }
  } omit {
    c1.ch1
    c1.ch3
    c1.ch4
    c1.ch5
    c1.ch6
    c1.ch7
    c2.ch0
    c2.ch2
    c2.ch3
    c2.ch4
    c2.ch5
    c2.ch6
    c2.ch7
  }
}
