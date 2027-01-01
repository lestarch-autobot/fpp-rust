module VT {
  enum E { X, Y }
  struct S { a: U32, b: F32 }
  vector B = <3: U16> U8
  vector C = <4> F32 default < 1, 2 > format "{.1f}"
  vector St = <3: U32> string size 80 default < "a", "b\"c" >
  array F = [2] C default [ < 1 >, < > ]
  vector VS = <2> S default < { a = 1 }, { b = 2 } >
  vector VV = <2: U8> C default < < 1 >, < > >
  vector V1 = <2: U8> C default < < 1 > >
  vector VE = <5> E default < E.X, E.Y >
  vector VB = <2: U8> bool default < true >
  vector Vr = <2: U8> U8 in [1, 5) default < 4 >
  type R = U8 in [1, 5)
  array RA = [3] R
  array RF = [2] F32 in (-1.5, --) default 0.25
  struct RS { x: R, y: [2] R, z: F32 in [0, 1], w: I32 in (--, -3] }
  port RP(r: R, ref q: R) -> I8 in [-1, 1]
  struct T { v: VV, w: [3] B, x: B } default { x = < 7 > }
  port P(b: B, ref s: VS) -> VE
  active component Comp {
    async input port p: P2
    output port q: P
    command recv port cmdIn
    command reg port cmdRegOut
    command resp port cmdResponseOut
    event port eventOut
    text event port textEventOut
    telemetry port tlmOut
    time get port timeGetOut
    param get port prmGetOut
    param set port prmSetOut
    product get port productGetOut
    product send port productSendOut
    async command CMD(b: B, s: St)
    event EV(b: VV) severity activity low format "{}"
    telemetry TV: VS
    param PV: B default < 1, 2 >
    product record RV: VV
    product record RA: B array
    product container CC
    output port rp: RP
    sync input port rpi: RP
    sync command RC(n: U8 in [1, 9])
    event RE(v: R, w: F32 in [0, 1]) severity activity low format "{} {}"
    telemetry RT: U32 in [0, 1000] update on change
    param RQ: F32 in [0, 1] default 0.5
    product record RR: R
    product record RRA: R array
  }
  port P2(b: B)
}
