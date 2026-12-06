dictionary constant k0 = 1
dictionary constant k1 = 1
dictionary constant k2 = 1
dictionary constant k3 = 1
dictionary constant k4 = 1
dictionary constant k5 = 1
dictionary constant k6 = 1
dictionary constant k7 = 1
dictionary constant k8 = 1
dictionary constant k9 = 1
dictionary constant k10 = 1
dictionary constant k11 = 1
dictionary constant k12 = 1
dictionary constant k13 = 1
dictionary constant k14 = 1
dictionary constant k15 = 1
dictionary constant k16 = 1
dictionary constant k17 = 1
dictionary constant k18 = 1
dictionary constant k19 = 1
dictionary constant k20 = 1
dictionary constant k21 = 1
dictionary constant k22 = 1
dictionary constant k23 = 1
dictionary constant k24 = 1
dictionary constant k25 = 1
dictionary constant k26 = 1
dictionary constant k27 = 1
dictionary constant k28 = 1
dictionary constant k29 = 1
dictionary constant k30 = 1
dictionary constant k31 = 1
dictionary constant k32 = 1
dictionary constant k33 = 1
dictionary constant k34 = 1
dictionary constant k35 = 1
dictionary constant k36 = 1
dictionary constant k37 = 1
dictionary constant k38 = 1
dictionary constant k39 = 1
dictionary array a0 = [2] U8
dictionary array a1 = [2] U8
dictionary array a2 = [2] U8
dictionary array a3 = [2] U8
dictionary array a4 = [2] U8
dictionary array a5 = [2] U8
dictionary array a6 = [2] U8
dictionary array a7 = [2] U8
dictionary array a8 = [2] U8
dictionary array a9 = [2] U8
dictionary array a10 = [2] U8
dictionary array a11 = [2] U8
dictionary array a12 = [2] U8
dictionary array a13 = [2] U8
dictionary array a14 = [2] U8
dictionary array a15 = [2] U8
dictionary array a16 = [2] U8
dictionary array a17 = [2] U8
dictionary array a18 = [2] U8
dictionary array a19 = [2] U8
dictionary array a20 = [2] U8
dictionary array a21 = [2] U8
dictionary array a22 = [2] U8
dictionary array a23 = [2] U8
dictionary array a24 = [2] U8
dictionary array a25 = [2] U8
dictionary array a26 = [2] U8
dictionary array a27 = [2] U8
dictionary array a28 = [2] U8
dictionary array a29 = [2] U8
dictionary array a30 = [2] U8
dictionary array a31 = [2] U8
dictionary array a32 = [2] U8
dictionary array a33 = [2] U8
dictionary array a34 = [2] U8
dictionary array a35 = [2] U8
dictionary array a36 = [2] U8
dictionary array a37 = [2] U8
dictionary array a38 = [2] U8
dictionary array a39 = [2] U8
passive component C {

  command recv port cmdIn
  command reg port cmdRegOut
  command resp port cmdResponseOut
  event port eventOut
  text event port textEventOut
  time get port timeGetOut
  telemetry port tlmOut
  param get port prmGetOut
  param set port prmSetOut


}
instance c: C base id 0x100
deployment topology T {
 instance c

}
