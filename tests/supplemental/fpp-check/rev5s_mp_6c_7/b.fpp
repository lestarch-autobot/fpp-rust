topology T {
  instance a
  instance BBBBAa
  instance BBAaBB
  instance BBAaAa
  instance i3
  instance i10
  instance AaBB
  connections G0 {
    AaBB.pout -> a.pin
    a.pout -> i3.pin[1]
    i3.pout -> a.pin
    a.pout -> AaBB.pin
    a.pout -> i10.pin
    a.pout[4] -> BBAaBB.pin
    i10.pout -> a.pin
    a.pout -> BBAaAa.pin
    BBBBAa.pout -> a.pin[1]
    BBAaBB.pout -> a.pin[4]
    BBAaAa.pout -> a.pin
    a.pout -> i3.pin
    a.pout[1] -> BBBBAa.pin
  }
}
