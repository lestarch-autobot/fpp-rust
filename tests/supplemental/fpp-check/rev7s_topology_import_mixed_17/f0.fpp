# a topology imports one topology per name; private and public instances mixed
passive component C {
  output port o: [40] P
  sync input port i: [40] P
}
instance xAaAaAa: C base id 256
instance q4_long_name_for_ordering: C base id 512
instance q6_long_name_for_ordering: C base id 768
instance q7_long_name_for_ordering: C base id 1024
instance q3_long_name_for_ordering: C base id 1280
instance xBBAaAa: C base id 1536
instance xBBAaBB: C base id 1792
instance q5_long_name_for_ordering: C base id 2048
instance xBBBBAa: C base id 2304
instance xBBBBBB: C base id 2560
instance q2_long_name_for_ordering: C base id 2816
instance q0_long_name_for_ordering: C base id 3072
instance q1_long_name_for_ordering: C base id 3328
instance q8_long_name_for_ordering: C base id 3584
instance xAaAaBB: C base id 3840
instance xAaBBBB: C base id 4096
instance xAaBBAa: C base id 4352
topology TxAaAaAa {
  instance xAaAaAa
  instance q4_long_name_for_ordering
  connections G {
    xAaAaAa.o -> q4_long_name_for_ordering.i
  }
  connections HxAaAaAa {
    q4_long_name_for_ordering.o -> xAaAaAa.i
  }
}
topology Tq4_long_name_for_ordering {
  instance q4_long_name_for_ordering
  instance q6_long_name_for_ordering
  connections G {
    q4_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
  connections Hq4_long_name_for_ordering {
    q6_long_name_for_ordering.o -> q4_long_name_for_ordering.i
  }
}
topology Tq6_long_name_for_ordering {
  instance q6_long_name_for_ordering
  instance q7_long_name_for_ordering
  connections G {
    q6_long_name_for_ordering.o -> q7_long_name_for_ordering.i
  }
  connections Hq6_long_name_for_ordering {
    q7_long_name_for_ordering.o -> q6_long_name_for_ordering.i
  }
}
topology Tq7_long_name_for_ordering {
  instance q7_long_name_for_ordering
  instance q3_long_name_for_ordering
  connections G {
    q7_long_name_for_ordering.o -> q3_long_name_for_ordering.i
  }
  connections Hq7_long_name_for_ordering {
    q3_long_name_for_ordering.o -> q7_long_name_for_ordering.i
  }
}
topology Tq3_long_name_for_ordering {
  instance q3_long_name_for_ordering
  instance xBBAaAa
  connections G {
    q3_long_name_for_ordering.o -> xBBAaAa.i
  }
  connections Hq3_long_name_for_ordering {
    xBBAaAa.o -> q3_long_name_for_ordering.i
  }
}
topology TxBBAaAa {
  instance xBBAaAa
  instance xBBAaBB
  connections G {
    xBBAaAa.o -> xBBAaBB.i
  }
  connections HxBBAaAa {
    xBBAaBB.o -> xBBAaAa.i
  }
}
topology TxBBAaBB {
  instance xBBAaBB
  instance q5_long_name_for_ordering
  connections G {
    xBBAaBB.o -> q5_long_name_for_ordering.i
  }
  connections HxBBAaBB {
    q5_long_name_for_ordering.o -> xBBAaBB.i
  }
}
topology Tq5_long_name_for_ordering {
  instance q5_long_name_for_ordering
  instance xBBBBAa
  connections G {
    q5_long_name_for_ordering.o -> xBBBBAa.i
  }
  connections Hq5_long_name_for_ordering {
    xBBBBAa.o -> q5_long_name_for_ordering.i
  }
}
topology TxBBBBAa {
  instance xBBBBAa
  instance xBBBBBB
  connections G {
    xBBBBAa.o -> xBBBBBB.i
  }
  connections HxBBBBAa {
    xBBBBBB.o -> xBBBBAa.i
  }
}
topology TxBBBBBB {
  instance xBBBBBB
  instance q2_long_name_for_ordering
  connections G {
    xBBBBBB.o -> q2_long_name_for_ordering.i
  }
  connections HxBBBBBB {
    q2_long_name_for_ordering.o -> xBBBBBB.i
  }
}
topology Tq2_long_name_for_ordering {
  instance q2_long_name_for_ordering
  instance q0_long_name_for_ordering
  connections G {
    q2_long_name_for_ordering.o -> q0_long_name_for_ordering.i
  }
  connections Hq2_long_name_for_ordering {
    q0_long_name_for_ordering.o -> q2_long_name_for_ordering.i
  }
}
topology Tq0_long_name_for_ordering {
  instance q0_long_name_for_ordering
  instance q1_long_name_for_ordering
  connections G {
    q0_long_name_for_ordering.o -> q1_long_name_for_ordering.i
  }
  connections Hq0_long_name_for_ordering {
    q1_long_name_for_ordering.o -> q0_long_name_for_ordering.i
  }
}
topology Tq1_long_name_for_ordering {
  instance q1_long_name_for_ordering
  instance q8_long_name_for_ordering
  connections G {
    q1_long_name_for_ordering.o -> q8_long_name_for_ordering.i
  }
  connections Hq1_long_name_for_ordering {
    q8_long_name_for_ordering.o -> q1_long_name_for_ordering.i
  }
}
topology Tq8_long_name_for_ordering {
  instance q8_long_name_for_ordering
  instance xAaAaBB
  connections G {
    q8_long_name_for_ordering.o -> xAaAaBB.i
  }
  connections Hq8_long_name_for_ordering {
    xAaAaBB.o -> q8_long_name_for_ordering.i
  }
}
topology TxAaAaBB {
  instance xAaAaBB
  instance xAaBBBB
  connections G {
    xAaAaBB.o -> xAaBBBB.i
  }
  connections HxAaAaBB {
    xAaBBBB.o -> xAaAaBB.i
  }
}
topology TxAaBBBB {
  instance xAaBBBB
  instance xAaBBAa
  connections G {
    xAaBBBB.o -> xAaBBAa.i
  }
  connections HxAaBBBB {
    xAaBBAa.o -> xAaBBBB.i
  }
}
topology TxAaBBAa {
  instance xAaBBAa
  instance xAaAaAa
  connections G {
    xAaBBAa.o -> xAaAaAa.i
  }
  connections HxAaBBAa {
    xAaAaAa.o -> xAaBBAa.i
  }
}
topology Top {
  import TxAaBBAa
  import TxAaBBBB
  import TxAaAaBB
  import Tq8_long_name_for_ordering
  import Tq1_long_name_for_ordering
  import Tq0_long_name_for_ordering
  import Tq2_long_name_for_ordering
  import TxBBBBBB
  import TxBBBBAa
  import Tq5_long_name_for_ordering
  import TxBBAaBB
  import TxBBAaAa
  import Tq3_long_name_for_ordering
  import Tq7_long_name_for_ordering
  import Tq6_long_name_for_ordering
  import Tq4_long_name_for_ordering
  import TxAaAaAa
}
