array A627864 = [2] string
type T437931 = string size 20
instance i496: C239 base id 15732736 queue size 10 stack size 1024 priority 10
instance i483: C239 base id 2101248 queue size 10 stack size 1024 priority 10
array A124787 = [4] I16
constant c3 = 30
type T89 = S18
instance i512: C239 base id 32509952 queue size 10 stack size 1024 priority 10
array A71 = [5] I8
array A65 = [2] U8
instance i594151: C239 base id 0x1801000 queue size 10 stack size 1024 priority 10
array A723863 = [2] E314417
array A85 = [1] I64
topology Top710890 {
  time connections instance psrc
  instance i485
  connections G516 {
    i492.p240 -> i511.p327
    i510.p331 -> i504.p327
  }
  instance i482
  instance i509
  instance i510
  instance i483
  instance i497
  command connections instance psrc
  instance i490
  instance i512
  instance i492
  instance i880370
  instance i594151
  instance i556597
  instance i504
  connections G896970 {
    i512.p240 -> i499.p327
    i556597.p240 -> i511.p327
  }
  instance i511
  instance i499
  instance i487
  instance i488
  instance psrc
}
array A79 = [1] F32
constant c6 = 65
array A69 = [4] S18
array A56 = [6] U8
instance i556597: C239 base id 0xe01000 queue size 10 stack size 1024 priority 10
port P132(ref a133: A60, a134: string, ref a135: A73, ref a185057: I16, a137: A81)
array A70 = [6] I8
enum E314417: I32 { M8, M9, M10, M11 } default M11
constant c569319 = 6 + 6
instance i501: C239 base id 20975616 queue size 10 stack size 1024 priority 10
instance i507: C239 base id 27267072 queue size 10 stack size 1024 priority 10
instance i504: C325 base id 0x1701000 queue size 10
array A78 = [4] I8
struct S18 { m19: bool, m158740: U64, m21: string, m22: F32, m23: U16, m24: F32, m25: I8, m26: string, m27: I32, m28: U8, m29: I16, m30: string size 20, m31: I32, m32: bool, m33: U32, m34: U64, m35: E314417, m36: F32, m37: F32, m312719: I8, m588316: I8, m40: I16, m41: I16, m42: string, m43: F64, m44: I16, m45: F32, m46: U32, m47: F64, m48: string size 20, m49: U16, m755880: I32, m51: U8, m482573: U16 }
array A627463 = [4] I64
struct S12 { m13: I64, m14: U8, m15: I32, m16: F32, m17: bool }
array A81 = [5] U8
array A55 = [4] U32
array A82 = [2] bool
active component C239 {
  telemetry ch271: A69 update on change
  telemetry ch15227: T88
  param prm298: bool default false id 2000
  param prm305: I8 default 1
  telemetry ch269: T88 id 2500 update on change
  param prm284: I16 default 0
  async command CMD241() opcode 10100
  param prm286: F32 default 1
  telemetry ch272: A58
  internal port ip61883(a318: U32)
  param prm293: bool default true id 1501
  text event port textOut
  internal port ip323(a324: U32)
  param prm282: U16 default 0
  telemetry ch274: A69 update on change
  param set port prmSetOut
  telemetry ch277: A59 id 3300
  telemetry ch276: T88
  param prm902938: I32 default 1
  param prm306: U16 default 1 id 2800
  telemetry ch779039: S12 update on change
  param prm311: U16 default 1
  telemetry ch250: U64 id 602 update on change
  param prm283: U16 default 0 id 501
  telemetry ch266: A71 update on change
  telemetry ch267: T87 id 2302
  telemetry ch249: T88
  param prm279: bool default false
  telemetry ch256: A65 id 1200 update on change
  telemetry ch265: A723863 id 2100 update on change
  telemetry ch273: string size 20 id 2900
  param prm302: F32 default 0
  telemetry ch260: A90120 update on change
  telemetry ch220706: A90120
  param get port prmGetOut
  param prm525041: bool default true id 1902
  internal port ip587543(a322: U32) priority 2
  param prm290: I64 default 0
  param prm304: F64 default 1 id 2602
  telemetry port tlmOut
  telemetry ch252: A71
  event Ev244(a243: I16) severity fatal format "{}x"
  command recv port cmdIn
  param prm280: I16 default 0 id 202
  telemetry ch261: bool id 1702
  telemetry ch258: A68
  telemetry ch247: A704988 id 302 update on change
  internal port ip313(a181170: U32) priority 2
  param prm296: U16 default 0 id 1800
  internal port ip319(a320: U32) drop
  param prm308: I32 default 1
  param prm287: F64 default 1
  param prm285: I64 default 0
  telemetry ch254: T459168 id 1000 update on change
  internal port ip315(a316: U32)
  telemetry ch248: T89 id 400 update on change
  telemetry ch246: T89 update on change
  param prm697861: U8 default 0 id 1701
  param prm291: I32 default 0
  command resp port cmdRespOut
  telemetry ch259: A83 update on change
  param prm299: I32 default 0 id 2101
  command reg port cmdRegOut
  telemetry ch268: A85 update on change
  param prm288: U8 default 0 id 1001
  param prm309: U32 default 1
  event port logOut
  telemetry ch275: A71 update on change
  param prm289: I32 default 0
  telemetry ch473036: A83
  param prm240946: bool default true
  time get port timeOut
  param prm301: I16 default 1
  param prm292: U32 default 1
  param prm294: I32 default 0 id 1601
  telemetry ch365638: U16 update on change
  telemetry ch263: A61 update on change
  telemetry ch257: T88
  telemetry ch262: E314417 id 1802 update on change
  param prm556404: I8 default 1
  telemetry ch245: F64
  param prm388571: bool default false
  param prm310: U64 default 1 id 3201
  telemetry ch251: I32 update on change
  event Ev242() severity diagnostic format "x" throttle 3
  param prm124453: I32 default 0
  output port p240: P127
}
array A68 = [5] F64
type T88 = E314417
state machine SM361484 {
  signal s268221: A71
  signal s192: A83327
  signal s193: A73
  signal s340461: A627463
  signal s195: A78
  signal s196: S12
  action act197
  action act703222
  action act199
  action act411057
  action act201
  action act202
  action act203
  action act204
  action act205
  action act206
  action act207
  action act208
  action act209
  action act210
  action act211
  action act212
  action act213
  action act214
  action act215
  action act216
  action act217
  action act218
  action act219
  action act220
  action act221
  action act222
  action act223
  action act224
  action act225
  action act226
  action act227
  action act228
  action act229
  action act230
  guard g932977
  signal tick
  choice Ch238 { if g932977 enter St555620 else enter St237 }
  state St555620 {
    on tick enter St233
  }
  state St233 {
    on tick enter St234
    on s196 enter St237
  }
  state St234 {
    on tick enter St446501
    on s196 enter St233
  }
  state St446501 {
    on tick enter St306393
    on s340461 enter St234
    on s195 enter St306393
  }
  state St306393 {
    on tick enter St237
    on s193 enter St555620
    on s195 enter St306393
  }
  state St237 {
    on tick enter Ch238
  }
  initial enter St555620
}
array A74 = [2] E314417
array A64 = [5] U16
array A658862 = [3] I16
instance i511: C325 base id 0x1e01000 queue size 10
instance i486: C325 base id 0x501000 queue size 10
array A86 = [6] string size 20
constant c4 = 2 + 6
type T87 = string
type T459168 = I64
instance i494: C239 base id 0xd01000 queue size 10 stack size 1024 priority 10
instance i508: C325 base id 28315648 queue size 10
constant c5 = c3 + 1
