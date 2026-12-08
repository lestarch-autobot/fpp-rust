module M {
enum E { X_bZx9yxAx, az_BBY9_, Q0yKbByb }
struct S { QYaykAb: U8, akaKK: U8, YxY0Yk00: U8 }
dictionary type qZA = U16
enum a9B { A, B }
dictionary array YkyKz0_ = [2] U8
dictionary constant c_xxAY = 1.5
dictionary constant XzzAA9Ky9A = 1
dictionary constant Z0 = "s"
}
active component C {
  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut
  product get port productGetOut
  product request port productRequestOut
  async product recv port productRecvIn
  product send port productSendOut
  async command _KAaxxk
  async command aYxZ_z_
  async command X
  event Y severity activity high format "x"
  event bx severity activity high format "x"
  event Q severity activity high format "x"
  telemetry XzxzbYa: M.S
  telemetry ZZbK00: M.S
  telemetry q0yKxy_Ax: M.S
  param Q0yYY: U8
  param X0z_z: U8
  param Qak0xZ: U8
  product record axxybay: M.E
  product record ZZyZxYzY: M.E
  product record a: M.E
  product container Zy9zx
  product container ZZb
  product container ZKxzzk

}
instance _k: C base id 65536 queue size 10 stack size 1024 priority 1
instance ayYbz_Bykz: C base id 131072 queue size 10 stack size 1024 priority 1
instance Xby0yY: C base id 196608 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance ayYbz_Bykz
  instance Xby0yY
  instance _k
  telemetry packets ca9K {
    packet ZyKB9k group 1 { ayYbz_Bykz.ZZbK00, Xby0yY.q0yKxy_Ax, ayYbz_Bykz.q0yKxy_Ax, Xby0yY.q0yKxy_Ax }
    packet cZ group 3 { Xby0yY.q0yKxy_Ax, Xby0yY.ZZbK00, Xby0yY.q0yKxy_Ax }
    packet X9zBkAa_BZ group 3 { Xby0yY.q0yKxy_Ax, Xby0yY.XzxzbYa }
  } omit { ayYbz_Bykz.XzxzbYa, _k.XzxzbYa, _k.ZZbK00, _k.q0yKxy_Ax }
  telemetry packets Q_YBaY9 {
    packet ZyKB9k group 1 { ayYbz_Bykz.ZZbK00, Xby0yY.q0yKxy_Ax, ayYbz_Bykz.q0yKxy_Ax, Xby0yY.q0yKxy_Ax }
    packet cZ group 3 { Xby0yY.q0yKxy_Ax, Xby0yY.ZZbK00, Xby0yY.q0yKxy_Ax }
    packet X9zBkAa_BZ group 3 { Xby0yY.q0yKxy_Ax, Xby0yY.XzxzbYa }
  } omit { ayYbz_Bykz.XzxzbYa, _k.XzxzbYa, _k.ZZbK00, _k.q0yKxy_Ax }
  telemetry packets Q_ZBK {
    packet ZyKB9k group 1 { ayYbz_Bykz.ZZbK00, Xby0yY.q0yKxy_Ax, ayYbz_Bykz.q0yKxy_Ax, Xby0yY.q0yKxy_Ax }
    packet cZ group 3 { Xby0yY.q0yKxy_Ax, Xby0yY.ZZbK00, Xby0yY.q0yKxy_Ax }
    packet X9zBkAa_BZ group 3 { Xby0yY.q0yKxy_Ax, Xby0yY.XzxzbYa }
  } omit { ayYbz_Bykz.XzxzbYa, _k.XzxzbYa, _k.ZZbK00, _k.q0yKxy_Ax }
}
