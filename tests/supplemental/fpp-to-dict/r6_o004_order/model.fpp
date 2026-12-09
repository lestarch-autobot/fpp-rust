module M {
enum E { XAY09, cA, a_zkkaB, QZzkbKAzB }
struct S { akzBb: U8, YyKYK: U8, ZK: U8, Z_BbB9z: U8 }
dictionary type bKzazxYzK = U16
dictionary array Q00x = [2] U8
type Y9bBzzK = E
enum aa { A, B }
dictionary constant _Zy_BZAKaY = E.XAY09
dictionary constant XkxxK = 1
dictionary constant XZ = "s"
dictionary constant c9aaZ = E.XAY09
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
  async command Z
  async command ZZbky
  async command _yKAzxB9zb
  async command YxbZxaZ
  event abZkkZzx severity activity high format "x"
  event bB0BAaaa severity activity high format "x"
  event cybxa_9xBZ severity activity high format "x"
  event aK severity activity high format "x"
  telemetry Qk0yB: M.S
  telemetry qB90: M.S
  telemetry q: M.S
  telemetry X9By0KB: M.S
  param qaaz: U8
  param Y_Bk: U8
  param XKzbZaZ: U8
  param b0yyKkYYa9: U8
  product record _0: M.E
  product record XbZzy9kyZK: M.E
  product record _BykykzZ0: M.E
  product record qK: M.E
  product container Ya0x
  product container cyKaK
  product container cx9Y00Bk
  product container abax

}
instance Y0: C base id 65536 queue size 10 stack size 1024 priority 1
instance __aB: C base id 131072 queue size 10 stack size 1024 priority 1
instance cZK_kk9_9a: C base id 196608 queue size 10 stack size 1024 priority 1
instance b: C base id 262144 queue size 10 stack size 1024 priority 1
deployment topology T {
  instance b
  instance cZK_kk9_9a
  instance __aB
  instance Y0
  telemetry packets c9KZz_ {
    packet c group 5 { Y0.X9By0KB, Y0.Qk0yB }
    packet YKAA_9 group 3 { __aB.X9By0KB }
    packet _kz0 group 4 {  }
    packet XK0AAAxk group 1 { __aB.qB90 }
  } omit { b.Qk0yB, b.qB90, b.q, b.X9By0KB, cZK_kk9_9a.Qk0yB, cZK_kk9_9a.qB90, cZK_kk9_9a.q, cZK_kk9_9a.X9By0KB, __aB.Qk0yB, __aB.q, Y0.qB90, Y0.q }
  telemetry packets aay {
    packet c group 5 { Y0.X9By0KB, Y0.Qk0yB }
    packet YKAA_9 group 3 { __aB.X9By0KB }
    packet _kz0 group 4 {  }
    packet XK0AAAxk group 1 { __aB.qB90 }
  } omit { b.Qk0yB, b.qB90, b.q, b.X9By0KB, cZK_kk9_9a.Qk0yB, cZK_kk9_9a.qB90, cZK_kk9_9a.q, cZK_kk9_9a.X9By0KB, __aB.Qk0yB, __aB.q, Y0.qB90, Y0.q }
  telemetry packets Y_ {
    packet c group 5 { Y0.X9By0KB, Y0.Qk0yB }
    packet YKAA_9 group 3 { __aB.X9By0KB }
    packet _kz0 group 4 {  }
    packet XK0AAAxk group 1 { __aB.qB90 }
  } omit { b.Qk0yB, b.qB90, b.q, b.X9By0KB, cZK_kk9_9a.Qk0yB, cZK_kk9_9a.qB90, cZK_kk9_9a.q, cZK_kk9_9a.X9By0KB, __aB.Qk0yB, __aB.q, Y0.qB90, Y0.q }
  telemetry packets bkYx9_A_ {
    packet c group 5 { Y0.X9By0KB, Y0.Qk0yB }
    packet YKAA_9 group 3 { __aB.X9By0KB }
    packet _kz0 group 4 {  }
    packet XK0AAAxk group 1 { __aB.qB90 }
  } omit { b.Qk0yB, b.qB90, b.q, b.X9By0KB, cZK_kk9_9a.Qk0yB, cZK_kk9_9a.qB90, cZK_kk9_9a.q, cZK_kk9_9a.X9By0KB, __aB.Qk0yB, __aB.q, Y0.qB90, Y0.q }
}
