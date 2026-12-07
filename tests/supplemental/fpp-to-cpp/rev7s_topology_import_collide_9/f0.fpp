# a topology imports one topology per name; private and public instances mixed
passive component C {
  output port o: [40] P
  sync input port i: [40] P
}
instance xAaAaAaAa: C base id 256
instance xAaAaAaBB: C base id 512
instance xAaAaBBAa: C base id 768
instance xAaAaBBBB: C base id 1024
instance xAaBBAaAa: C base id 1280
instance xAaBBAaBB: C base id 1536
instance xAaBBBBAa: C base id 1792
instance xAaBBBBBB: C base id 2048
instance xBBAaAaAa: C base id 2304
topology TxAaAaAaAa {
  instance xAaAaAaAa
  instance xAaAaAaBB
  connections G {
    xAaAaAaAa.o -> xAaAaAaBB.i
  }
  connections HxAaAaAaAa {
    xAaAaAaBB.o -> xAaAaAaAa.i
  }
}
topology TxAaAaAaBB {
  instance xAaAaAaBB
  instance xAaAaBBAa
  connections G {
    xAaAaAaBB.o -> xAaAaBBAa.i
  }
  connections HxAaAaAaBB {
    xAaAaBBAa.o -> xAaAaAaBB.i
  }
}
topology TxAaAaBBAa {
  instance xAaAaBBAa
  instance xAaAaBBBB
  connections G {
    xAaAaBBAa.o -> xAaAaBBBB.i
  }
  connections HxAaAaBBAa {
    xAaAaBBBB.o -> xAaAaBBAa.i
  }
}
topology TxAaAaBBBB {
  instance xAaAaBBBB
  instance xAaBBAaAa
  connections G {
    xAaAaBBBB.o -> xAaBBAaAa.i
  }
  connections HxAaAaBBBB {
    xAaBBAaAa.o -> xAaAaBBBB.i
  }
}
topology TxAaBBAaAa {
  instance xAaBBAaAa
  instance xAaBBAaBB
  connections G {
    xAaBBAaAa.o -> xAaBBAaBB.i
  }
  connections HxAaBBAaAa {
    xAaBBAaBB.o -> xAaBBAaAa.i
  }
}
topology TxAaBBAaBB {
  instance xAaBBAaBB
  instance xAaBBBBAa
  connections G {
    xAaBBAaBB.o -> xAaBBBBAa.i
  }
  connections HxAaBBAaBB {
    xAaBBBBAa.o -> xAaBBAaBB.i
  }
}
topology TxAaBBBBAa {
  instance xAaBBBBAa
  instance xAaBBBBBB
  connections G {
    xAaBBBBAa.o -> xAaBBBBBB.i
  }
  connections HxAaBBBBAa {
    xAaBBBBBB.o -> xAaBBBBAa.i
  }
}
topology TxAaBBBBBB {
  instance xAaBBBBBB
  instance xBBAaAaAa
  connections G {
    xAaBBBBBB.o -> xBBAaAaAa.i
  }
  connections HxAaBBBBBB {
    xBBAaAaAa.o -> xAaBBBBBB.i
  }
}
topology TxBBAaAaAa {
  instance xBBAaAaAa
  instance xAaAaAaAa
  connections G {
    xBBAaAaAa.o -> xAaAaAaAa.i
  }
  connections HxBBAaAaAa {
    xAaAaAaAa.o -> xBBAaAaAa.i
  }
}
topology Top {
  import TxBBAaAaAa
  import TxAaBBBBBB
  import TxAaBBBBAa
  import TxAaBBAaBB
  import TxAaBBAaAa
  import TxAaAaBBBB
  import TxAaAaBBAa
  import TxAaAaAaBB
  import TxAaAaAaAa
}
